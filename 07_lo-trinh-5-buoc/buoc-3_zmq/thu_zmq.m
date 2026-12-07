% thu_zmq.m  Bước 3 - máy thu "bo ảo": nhận dòng mẫu qua ZeroMQ (SUB), tự tìm và giải khung.
% Chạy trong cửa sổ MATLAB thứ hai, trước hoặc sau phat_zmq.m đều được.
% Tham số có thể đặt trước khi chạy, ví dụ:  soSlot = 50; run('thu_zmq.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));
run(fullfile(goc, 'startup.m'));
if ~exist('diaChi', 'var'), diaChi = 'tcp://127.0.0.1:5555'; end
if ~exist('soSlot', 'var'), soSlot = 30;  end   % dừng sau khi giải được chừng này slot
if ~exist('choToiDa', 'var'), choToiDa = 10; end % giây không nhận được gói nào thì dừng

% Payload giống máy phát (seed 1): máy thu thật không biết, ở đây chỉ để đo BER.
p = themDMRS(nrParams('modOrder', 4), 1);
rng(1);  bits = randi([0 1], p.nData*2, 1);

% --- ZMQ SUB: đăng ký mọi gói (bộ lọc rỗng); timeout để không treo khi máy phát tắt ---
zmq = py.importlib.import_module('zmq');
ctx = zmq.Context();
sub = ctx.socket(zmq.SUB);
sub.connect(diaChi);
sub.setsockopt(zmq.SUBSCRIBE, py.bytes(uint8([])));
sub.setsockopt(zmq.RCVTIMEO, int32(1000*choToiDa));
donDep = onCleanup(@() ctx.destroy(int32(0)));
fprintf('Đang nghe %s\n', diaChi);

% --- Vòng thu: nối gói vào buf, lấy hết slot có thể, giải, đo BER ---
buf = [];  nLoi = [];  xCuoi = [];  nGoi = 0;
while numel(nLoi) < soSlot
    try
        buf = [buf; moGoiIQ(uint8(sub.recv()))]; %#ok<AGROW>
    catch
        fprintf('Quá %d s không nhận được gói: dừng.\n', choToiDa);  break
    end
    nGoi = nGoi + 1;
    while numel(nLoi) < soSlot
        [slot, buf] = layKhungTuDong(buf, p);
        if isempty(slot), break; end
        Y = ofdmDemod(slot, p);
        xCuoi = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
        nLoi(end+1) = sum(qamDemod(xCuoi, p) ~= bits); %#ok<AGROW>
        fprintf('Slot %3d: %4d bit lỗi / %d\n', numel(nLoi), nLoi(end), numel(bits));
    end
end
if ~isempty(nLoi)
    fprintf('Tổng: %d gói, %d slot, BER %.2e\n', nGoi, numel(nLoi), sum(nLoi)/(numel(nLoi)*numel(bits)));
    figure('Name', 'Chom sao ZMQ', 'Theme', 'light');
    plot(real(xCuoi), imag(xCuoi), '.');  axis equal; grid on;
    title(sprintf('Bước 3 (ZMQ): chòm sao slot cuối, %d bit lỗi', nLoi(end)));
    exportgraphics(gcf, fullfile(goc, '06_ket-qua', 'hinh', 'buoc3_chom-sao-zmq.png'));
end
