% phat_zmq.m  Bước 3 - máy phát "bo ảo": phát dòng khung SISO liên tục qua ZeroMQ (PUB).
% Chạy trong cửa sổ MATLAB thứ nhất, để chạy; mở cửa sổ thứ hai chạy thu_zmq.m lúc nào cũng được.
% Dừng: Ctrl+C (hoặc đặt soGoi hữu hạn).
% Tham số có thể đặt trước khi chạy, ví dụ:  snrdB = 15; run('phat_zmq.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % lùi 3 cấp về gốc project
run(fullfile(goc, 'startup.m'));
if ~exist('cong', 'var'),   cong = 5555;   end   % cổng TCP
if ~exist('snrdB', 'var'),  snrdB = 20;    end   % SNR khi g = 1 (SNR thật thấp hơn 6 dB)
if ~exist('cfoHz', 'var'),  cfoHz = 9e3;   end   % lệch tần số của "bo"
if ~exist('goi', 'var'),    goi = 4096;    end   % số mẫu mỗi gói
if ~exist('tocDo', 'var'),  tocDo = 1e6;   end   % mẫu/giây gửi đi (MATLAB không kịp 7.68 MS/s thời gian thực)
if ~exist('soGoi', 'var'),  soGoi = Inf;   end

% --- Khung phát: payload cố định (seed 1) để máy thu biết trước và tự tính BER ---
p = themDMRS(nrParams('modOrder', 4), 1);
rng(1);  bits = randi([0 1], p.nData*2, 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
L = numel(khung);

% --- ZMQ PUB: không chờ ai nghe; máy thu bật sau chỉ nhận từ lúc kết nối, như radio ---
zmq = py.importlib.import_module('zmq');
ctx = zmq.Context();
pub = ctx.socket(zmq.PUB);
pub.bind(sprintf('tcp://*:%d', cong));
donDep = onCleanup(@() ctx.destroy(int32(0)));
fprintf('Đang phát ở cổng %d: SNR %g dB, CFO %g Hz, %d mẫu/gói, %.2g mẫu/s\n', cong, snrdB, cfoHz, goi, tocDo);

% --- Vòng phát: lấy goi mẫu kế tiếp của dòng khung lặp, qua kênh, gửi ---
k = struct('fs', p.fs, 'cfoHz', cfoHz, 'snrdB', snrdB);
n0 = 0;  i = 0;  t0 = tic;
while i < soGoi
    idx = mod(n0 + (0:goi-1), L) + 1;               % dòng tuần hoàn: khung nối sát khung
    k.n0 = n0;                                      % CFO liên tục pha giữa các gói
    pub.send(py.bytes(goiIQ(kenhTruyen(khung(idx), k))));
    n0 = n0 + goi;  i = i + 1;
    % Giữ tốc độ trung bình tocDo: ngủ nếu đang gửi nhanh hơn.
    tre = n0/tocDo - toc(t0);
    if tre > 0, pause(tre); end
    if mod(i, 200) == 0, fprintf('Đã gửi %d gói (%.1f khung)\n', i, n0/L); end
end
fprintf('Xong: %d gói.\n', i);
