function xHat = canBang(Y, H, p, kieu, sigma2)
% canBang  Bù ảnh hưởng của kênh trên từng ô dữ liệu.
%   xHat = canBang(Y, H, p, kieu)           SISO, như bước 2b
%   xHat = canBang(Y, H, p, kieu, sigma2)   MIMO (bước 2f), xHat [nData x nLop]
%   kieu  : 'ZF'   x = H^-1 * y               (khử hết nhiễu xuyên lớp, nhưng khuếch đại nhiễu)
%           'MMSE' x = (H'H + sigma2*I)^-1 H' y (cân bằng giữa khử xuyên lớp và nhiễu)
%   sigma2: phương sai nhiễu mỗi ô. Chỉ MMSE dùng; sigma2 = 0 thì MMSE = ZF.
if nargin < 5, sigma2 = 0; end
if ~any(strcmp(kieu, {'ZF', 'MMSE'}))
    error('canBang:kieu', 'Chưa hỗ trợ kiểu cân bằng "%s".', kieu);
end

if p.nLop == 1
    % SISO: H là một số mỗi ô; ZF = chia, MMSE = conj(H) y / (|H|^2 + sigma2).
    h = H(p.idxData);  y = Y(p.idxData);
    if strcmp(kieu, 'ZF'), sigma2 = 0; end
    xHat = conj(h) .* y ./ (abs(h).^2 + sigma2);
else
    % MIMO: mỗi ô là một hệ y (nRx x 1) = H (nRx x nLop) * x, giải riêng từng ô.
    idx = p.idxData(:, 1);                            % vị trí ô dữ liệu trong một lưới
    nRx = size(Y, 3);
    Yd = reshape(Y, [], nRx);          Yd = Yd(idx, :);
    Hd = reshape(H, [], nRx, p.nLop);  Hd = Hd(idx, :, :);
    if strcmp(kieu, 'ZF'), sigma2 = 0; end
    xHat = zeros(numel(idx), p.nLop);
    for i = 1:numel(idx)
        Hi = reshape(Hd(i, :, :), nRx, p.nLop);
        % Cùng một công thức cho cả hai: sigma2 = 0 chính là ZF (với H vuông khả nghịch).
        xHat(i, :) = ((Hi'*Hi + sigma2*eye(p.nLop)) \ (Hi' * Yd(i, :).')).';
    end
end
% Kênh ước lượng bằng 0 (ví dụ đồng bộ hỏng, cắt nhầm đoạn toàn 0) cho 0/0 = NaN;
% đặt các ô đó bằng 0 để giải QAM không lỗi (bit ở đó coi như hỏng).
xHat(~isfinite(xHat)) = 0;
end
