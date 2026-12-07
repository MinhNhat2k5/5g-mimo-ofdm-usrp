function b = goiIQ(x)
% goiIQ  Mẫu IQ phức -> byte dạng fc32 để gửi qua ZMQ hoặc ghi file (bước 3, 4).
%   b = goiIQ(x)   x: vector phức N mẫu; b: uint8 hàng, 8*N byte = [I1 Q1 I2 Q2 ...] float32.
% Vì sao fc32: đúng kiểu gr_complex của GNU Radio (và file của UHD), nên bước 4 dùng lại được.
% Vì sao không đổi thứ tự byte: Windows và Ubuntu trên x86 đều little-endian như typecast.
x = x(:);
b = typecast(single(reshape([real(x) imag(x)].', [], 1)), 'uint8').';
end
