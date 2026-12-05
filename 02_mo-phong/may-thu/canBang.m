function xHat = canBang(Y, H, p, kieu)
% canBang  Bù ảnh hưởng của kênh trên từng ô dữ liệu (SISO).
%   xHat = canBang(Y, H, p, kieu)
%   kieu : 'ZF' (zero forcing): chia cho đáp ứng kênh, xHat = Y / H.
% SISO: ZF chỉ là phép chia từng ô. Bước 2f sẽ thêm MIMO và MMSE.
switch kieu
    case 'ZF'
        xHat = Y(p.idxData) ./ H(p.idxData);
        % Kênh ước lượng bằng 0 (ví dụ đồng bộ hỏng, cắt nhầm đoạn toàn 0) cho 0/0 = NaN;
        % đặt các ô đó bằng 0 để giải QAM không lỗi (bit ở đó coi như hỏng).
        xHat(~isfinite(xHat)) = 0;
    otherwise
        error('canBang:kieu', 'Chưa hỗ trợ kiểu cân bằng "%s".', kieu);
end
end
