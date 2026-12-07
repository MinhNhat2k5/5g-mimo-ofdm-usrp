function x = moGoiIQ(b)
% moGoiIQ  Byte fc32 -> mẫu IQ phức (cột, double). Ngược với goiIQ.
%   x = moGoiIQ(b)   b: uint8, số byte chia hết cho 8.
f = double(typecast(uint8(b(:)), 'single'));   % double để các khối sau tính như mô phỏng
x = complex(f(1:2:end), f(2:2:end));
end
