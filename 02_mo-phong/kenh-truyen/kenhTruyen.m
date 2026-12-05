function rx = kenhTruyen(tx, k)
% kenhTruyen  Mô phỏng kênh giữa máy phát và máy thu. Thay cho dòng rx = tx của bước 1.
%   rx = kenhTruyen(tx, k)
%   tx : vector mẫu IQ phát (cột)
%   k  : struct cấu hình. Mỗi trường là một "công tắc" lỗi; thiếu trường = tắt lỗi đó.
%        k.snrdB : SNR (dB) theo Es/N0 trên mỗi sóng mang con. Inf = không nhiễu.
% Vì sao vào/ra là mẫu IQ: để bước 4 thay hàm này bằng bo USRP mà không sửa máy phát/thu.
% Các bước 2b-2f sẽ thêm trường mới (đa đường, lệch thời gian, CFO...) vào đây.

rx = tx;

% --- Nhiễu AWGN (bước 2a) ---
if isfield(k, 'snrdB') && ~isinf(k.snrdB)
    % Vì sao sigma^2 = 10^(-SNR/10): mỗi điểm QAM có công suất 1, và FFT unitary
    % (ofdmMod nhân sqrt(Nfft), ofdmDemod chia sqrt(Nfft)) giữ nguyên công suất nhiễu
    % mỗi ô. Nên nhiễu phương sai sigma^2 mỗi mẫu cho đúng SNR = 1/sigma^2 trên mỗi ô.
    sigma2 = 10^(-k.snrdB/10);
    % Nhiễu phức tròn: phần thực, phần ảo độc lập, mỗi phần mang một nửa công suất.
    nhieu = sqrt(sigma2/2) * complex(randn(size(tx)), randn(size(tx)));
    rx = rx + nhieu;
end
end
