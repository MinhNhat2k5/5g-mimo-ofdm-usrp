function x = read_complex64(filename)
    % Mở file để đọc
    fid = fopen(filename, 'r');
    if fid == -1
        error('Không thể mở file để đọc');
    end
    
    % Đọc dữ liệu float32 theo định dạng little-endian
    v = fread(fid, [2 Inf], 'float32', 'ieee-le'); 
    fclose(fid);
    
    % Ghép hàng 1 (I) và hàng 2 (Q) thành mảng số phức như quy ước
    x = complex(v(1,:), v(2,:));
    
    % Chuyển thành vector cột (tùy chọn để đồng nhất với các hàm 5G Toolbox)
    x = x(:);
end