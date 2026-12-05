function grid = chenDMRS(x, p)
% chenDMRS  Đặt ký hiệu dữ liệu và DMRS lên lưới tài nguyên. Thay taoLuoi từ bước 2b.
%   grid = chenDMRS(x, p)
%   x    : [nData x nLop] ký hiệu QAM (vector cột nếu 1 lớp)
%   grid : [nSC x nSym x nLop]
% p phải đã qua themDMRS.
if numel(x) ~= p.nData * p.nLop
    error('chenDMRS:soKyHieu', 'Cần %d ký hiệu, nhận %d.', p.nData*p.nLop, numel(x));
end
grid = zeros(p.nSC, p.nSym, p.nLop);
grid(p.idxData) = x;          % idxData đã gồm offset từng lớp nên gán một lần là đủ
grid(p.idxDMRS) = p.symDMRS;
end
