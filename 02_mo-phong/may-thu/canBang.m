function xHat = canBang(Y, H, p, kieu)
% canBang  Bù ảnh hưởng của kênh trên từng ô dữ liệu (SISO).
%   xHat = canBang(Y, H, p, kieu)
%   kieu : 'ZF' (zero forcing): chia cho đáp ứng kênh, xHat = Y / H.
% SISO: ZF chỉ là phép chia từng ô. Bước 2f sẽ thêm MIMO và MMSE.
switch kieu
    case 'ZF'
        xHat = Y(p.idxData) ./ H(p.idxData);
    otherwise
        error('canBang:kieu', 'Chưa hỗ trợ kiểu cân bằng "%s".', kieu);
end
end
