function x = docFileIQ(ten)
% docFileIQ  Đọc file fc32 (complex64) do GNU Radio "File Sink" ghi -> mẫu IQ phức (cột, double).
%   x = docFileIQ(ten)
fid = fopen(ten, 'r');
if fid < 0, error('docFileIQ:mo', 'Không mở được "%s".', ten); end
dong = onCleanup(@() fclose(fid));
b = fread(fid, Inf, 'uint8=>uint8');
% File Sink có thể bị dừng giữa chừng một mẫu: bỏ phần lẻ cuối không đủ 8 byte.
x = moGoiIQ(b(1 : 8*floor(numel(b)/8)));
end
