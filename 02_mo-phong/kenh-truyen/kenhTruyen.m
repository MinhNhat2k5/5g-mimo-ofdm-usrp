function [rx, tt] = kenhTruyen(tx, k)
% kenhTruyen  Mô phỏng kênh giữa máy phát và máy thu. Thay cho dòng rx = tx của bước 1.
%   [rx, tt] = kenhTruyen(tx, k)
%   tx : vector mẫu IQ phát (cột)
%   k  : struct cấu hình. Mỗi trường là một "công tắc" lỗi; thiếu trường = tắt lỗi đó.
%        k.snrdB : SNR (dB) theo Es/N0 trên mỗi sóng mang con. Inf = không nhiễu.   (2a)
%        k.tdl   : struct('loai','TDL-C','traiTre',100e-9) bật kênh đa đường 3GPP.  (2b)
%        k.fs    : tốc độ lấy mẫu (Hz), cần khi bật k.tdl.
%        k.treMau: số mẫu khung đến muộn (số nguyên >= 0).                        (2c)
%        k.cfoHz : lệch tần số máy thu so với máy phát (Hz), cần k.fs.             (2d)
%        k.catDAC: true = chặn phần thực, phần ảo ở ±1 như DAC của bo.            (2e)
%   tt : thông tin kênh thật (chỉ mô phỏng mới có), ví dụ tt.cir = đáp ứng xung.
% Vì sao vào/ra là mẫu IQ: để bước 4 thay hàm này bằng bo USRP mà không sửa máy phát/thu.
% Thứ tự áp dụng giống thực tế: đa đường -> (trễ, CFO: bước 2c, 2d) -> nhiễu ở máy thu.

rx = tx;
tt = struct('cir', 1, 'n0', 0);       % mặc định: kênh lý tưởng, đáp ứng xung = 1 tap

% --- Giới hạn DAC (bước 2e) ---
if isfield(k, 'catDAC') && k.catDAC
    % DAC ở máy phát nên áp đầu tiên. Bo N210 (UHD, mẫu float) chặn riêng I và Q ở ±1,
    % không giữ pha như bộ khuếch đại, nên cắt từng phần thay vì cắt theo |x|.
    rx = complex(min(max(real(rx), -1), 1), min(max(imag(rx), -1), 1));
end

% --- Đa đường TDL (bước 2b) ---
if isfield(k, 'tdl')
    [rx, tt] = quaKenhTDL(rx, k);
end

% --- Lệch thời gian (bước 2c) ---
if isfield(k, 'treMau') && k.treMau > 0
    % Máy thu bắt đầu ghi trước khi khung tới: chèn treMau mẫu 0 ở đầu.
    rx = [zeros(k.treMau, size(rx, 2)); rx];
end

% --- Lệch tần số CFO (bước 2d) ---
if isfield(k, 'cfoHz') && k.cfoHz ~= 0
    % Dao động máy thu lệch f Hz so với máy phát: tín hiệu sau trộn tần quay pha 2*pi*f*t.
    % n tính từ mẫu đầu bản ghi (gốc pha tuỳ ý, máy thu không biết, nên không ảnh hưởng).
    % k.n0 (bước 3): chỉ số mẫu đầu của đoạn này trong dòng liên tục, để pha nối liền giữa các gói.
    n0 = 0; if isfield(k, 'n0'), n0 = k.n0; end
    n = n0 + (0:size(rx, 1)-1).';
    rx = rx .* exp(1j*2*pi*k.cfoHz*n/k.fs);
end

% --- Nhiễu AWGN (bước 2a) ---
if isfield(k, 'snrdB') && ~isinf(k.snrdB)
    % Vì sao sigma^2 = 10^(-SNR/10): mỗi điểm QAM có công suất 1, và FFT unitary
    % (ofdmMod nhân sqrt(Nfft), ofdmDemod chia sqrt(Nfft)) giữ nguyên công suất nhiễu
    % mỗi ô. Nên nhiễu phương sai sigma^2 mỗi mẫu cho đúng SNR = 1/sigma^2 trên mỗi ô.
    sigma2 = 10^(-k.snrdB/10);
    % Nhiễu phức tròn: phần thực, phần ảo độc lập, mỗi phần mang một nửa công suất.
    nhieu = sqrt(sigma2/2) * complex(randn(size(rx)), randn(size(rx)));
    rx = rx + nhieu;
end
end

function [rx, tt] = quaKenhTDL(tx, k)
% Cho tín hiệu qua kênh TDL của 3GPP TR 38.901 (hàm nrTDLChannel của 5G Toolbox).
% persistent: tạo đối tượng kênh một lần, các lần sau chỉ reset để có mẫu kênh mới (nhanh hơn).
persistent ch khoaCu
nTx = size(tx, 2);
nRx = nTx;                                   % SISO 1x1; MIMO bước 2f dùng 2x2
if isfield(k.tdl, 'nRx'), nRx = k.tdl.nRx; end
khoa = sprintf('%s|%g|%g|%d|%d', k.tdl.loai, k.tdl.traiTre, k.fs, nTx, nRx);
if isempty(ch) || ~strcmp(khoa, khoaCu)
    ch = nrTDLChannel('DelayProfile', k.tdl.loai, 'DelaySpread', k.tdl.traiTre, ...
        'MaximumDopplerShift', 0, ...            % kênh tĩnh trong slot (trong phòng, không di chuyển)
        'SampleRate', k.fs, 'NumTransmitAntennas', nTx, 'NumReceiveAntennas', nRx, ...
        'NormalizeChannelOutputs', false, ...    % tự quản lý công suất phát ở máy phát
        'RandomStream', 'Global stream');        % dùng rng chung để kết quả lặp lại được
    khoaCu = khoa;
end
reset(ch);                                   % mỗi slot một mẫu kênh mới, độc lập

% Bộ lọc kênh làm tín hiệu trễ d mẫu; bù lại để đa đường không tự thêm trễ
% (lệch thời gian được mô phỏng riêng ở bước 2c).
d = info(ch).ChannelFilterDelay;
[y, g] = ch([tx; zeros(d, nTx)]);
rx = y(d+1:end, :);

% Đáp ứng xung thật: cir(n, t, r) = tổng các tia, mỗi tia = độ lợi x bộ lọc nội suy.
f = getPathFilters(ch);                      % [nTap x nTia]
gTia = reshape(g(1,:,:,:), size(g,2), nTx*nRx);   % kênh tĩnh: lấy hàng đầu
tt.cir = reshape(f * gTia, size(f,1), nTx, nRx);
tt.n0 = -d;                                  % tap đầu ứng với thời điểm -d
end
