function x = layDuLieu(grid, p)
% layDuLieu  Lấy ký hiệu dữ liệu ra khỏi lưới, bỏ ô DMRS. Ngược với chenDMRS.
%   x = layDuLieu(grid, p)   x: [nData x nLop]
x = grid(p.idxData);
end
