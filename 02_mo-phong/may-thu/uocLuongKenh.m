function H = uocLuongKenh(Y, p)
% uocLuongKenh  Ước lượng đáp ứng kênh trên mọi ô từ DMRS.
%   H = uocLuongKenh(Y, p)
%   SISO: Y, H [nSC x nSym].
%   MIMO (bước 2f): Y [nSC x nSym x nRx], H [nSC x nSym x nRx x nLop], H(:,:,r,t) = anten phát t -> thu r.
% Cách làm SISO:
%   1. LS tại ô DMRS: H = Y / X, vì X (DMRS) đã biết.
%   2. Nội suy tuyến tính theo tần số cho các ô giữa hai DMRS (và ngoại suy ở mép).
%   3. Giữ nguyên theo thời gian: kênh tĩnh trong 1 slot nên mọi symbol cùng đáp ứng.
[k, ~] = ind2sub([p.nSC p.nSym], p.idxDMRS(:,1));    % hàng (sóng mang con) của ô DMRS
if p.nLop == 1
    hLS = Y(p.idxDMRS(:,1)) ./ p.symDMRS(:,1);       % bước 1
    hTatCa = interp1(k, hLS, (1:p.nSC).', 'linear', 'extrap');   % bước 2
    H = repmat(hTatCa, 1, p.nSym);                    % bước 3
    return
end

% MIMO 2 cổng 1000/1001: cùng ô DMRS, cổng 1001 = cổng 1000 x [+1 -1] trên mỗi cặp ô liền kề.
% Mỗi ô thu được tổng của 2 anten phát, nên 1 ô không tách được; cần cặp ô:
%   z_a = h1 + h2,  z_b = h1 - h2  (z = Y / DMRS cổng 1000, giả sử kênh phẳng trên cặp ô)
%   => h1 = (z_a + z_b)/2, h2 = (z_a - z_b)/2.
% Vì sao bỏ dốc pha trước: lùi cửa sổ FFT luiFFT mẫu làm H quay exp(-j*2*pi*f*luiFFT/Nfft),
% ~0.2 rad trên một cặp ô (cách 2 sóng mang con) -> giả thiết "phẳng" sai, h1 rò sang h2
% (đo: sai số 1.1% so với 0.003% của SISO). Dốc này đã biết nên bỏ trước, trả lại sau.
a = 1:2:numel(k);  b = a + 1;                         % ô thứ nhất, thứ hai của từng cặp
kGiua = (k(a) + k(b)) / 2;                            % ước lượng thuộc về tần số giữa cặp
doc = exp(1j*2*pi*(p.scIdx - 1)*p.luiFFT/p.Nfft);     % bù dốc pha theo từng sóng mang con
nRx = size(Y, 3);
H = zeros(p.nSC, p.nSym, nRx, p.nLop);
for r = 1:nRx
    Yr = Y(:, :, r);
    z = Yr(p.idxDMRS(:,1)) ./ p.symDMRS(:,1) .* doc(k);
    hCap = [(z(a) + z(b))/2, (z(a) - z(b))/2];        % cột t = anten phát t
    if isfield(p, 'soCapLoc') && p.soCapLoc > 1
        % Lọc trượt sau khi bỏ dốc pha luiFFT (kênh đổi chậm theo tần số) để giảm nhiễu trước nội suy.
        hCap = movmean(hCap, p.soCapLoc, 1);
    end
    for t = 1:p.nLop
        h = interp1(kGiua, hCap(:, t), (1:p.nSC).', 'linear', 'extrap') ./ doc;
        H(:, :, r, t) = repmat(h, 1, p.nSym);
    end
end
end
