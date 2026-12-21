function ghiFileIQ(ten, x)
% ghiFileIQ  Ghi mẫu IQ phức ra file fc32 (complex64) cho GNU Radio "File Source" (bước 4).
%   ghiFileIQ(ten, x)   x: vector phức. Định dạng giống goiIQ (float32 I, Q xen kẽ, little-endian).
fid = fopen(ten, 'w');
if fid < 0, error('ghiFileIQ:mo', 'Không mở được "%s" để ghi.', ten); end
dong = onCleanup(@() fclose(fid));   % luôn đóng file, kể cả khi fwrite lỗi
fwrite(fid, goiIQ(x), 'uint8');
end
