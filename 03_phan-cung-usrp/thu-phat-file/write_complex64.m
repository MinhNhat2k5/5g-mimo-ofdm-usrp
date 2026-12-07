function write_complex64(filename, x)
    % x là mảng tín hiệu số phức (vector)
    
    % Tách phần thực (I) và phần ảo (Q)
    I = real(x);
    Q = imag(x);
    
    % Đảm bảo định dạng vector hàng để đan xen
    I = I(:)'; 
    Q = Q(:)';
    
    % Xen kẽ I và Q: tạo ma trận 2 hàng, sau đó trải thành vector cột
    v = [I; Q]; 
    v = v(:); 
    
    % Mở và ghi ra file định dạng float32, little-endian ('ieee-le')
    fid = fopen(filename, 'w');
    if fid == -1
        error('Không thể tạo file để ghi');
    end
    fwrite(fid, v, 'float32', 'ieee-le');
    fclose(fid);
end