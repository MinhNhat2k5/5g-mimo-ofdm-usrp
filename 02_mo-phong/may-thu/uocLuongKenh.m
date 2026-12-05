function H = uocLuongKenh(Y, p)
% uocLuongKenh  Ước lượng đáp ứng kênh trên mọi ô từ DMRS (SISO).
%   H = uocLuongKenh(Y, p)   Y, H: [nSC x nSym]
% Cách làm:
%   1. LS tại ô DMRS: H = Y / X, vì X (DMRS) đã biết.
%   2. Nội suy tuyến tính theo tần số cho các ô giữa hai DMRS (và ngoại suy ở mép).
%   3. Giữ nguyên theo thời gian: kênh tĩnh trong 1 slot nên mọi symbol cùng đáp ứng.
[k, ~] = ind2sub([p.nSC p.nSym], p.idxDMRS(:,1));    % hàng (sóng mang con) của ô DMRS
hLS = Y(p.idxDMRS(:,1)) ./ p.symDMRS(:,1);           % bước 1
hTatCa = interp1(k, hLS, (1:p.nSC).', 'linear', 'extrap');   % bước 2
H = repmat(hTatCa, 1, p.nSym);                        % bước 3
end
