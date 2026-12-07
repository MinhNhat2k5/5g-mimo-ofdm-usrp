function tests = test_zmq
% Test bước 3 - "bo ảo" qua ZeroMQ (testplan_buoc3 Z1-Z6).
tests = functiontests(localfunctions);
end

function [dong, bits, p] = taoDong(nKhung, k)
% Dòng nKhung khung SISO nối sát nhau, cùng payload, qua kênh k (CFO, nhiễu) một lần.
p = themDMRS(nrParams('modOrder', 4), 1);
s = rng;  rng(1);  bits = randi([0 1], p.nData*2, 1);  rng(s);   % payload cố định
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
dong = kenhTruyen(repmat(khung, nKhung, 1), k);
end

function [nLoi, nSlot] = giaiDong(dong, bits, p, goi)
% Đưa dòng vào theo gói `goi` mẫu, lấy và giải mọi slot. Trả bit lỗi mỗi slot.
buf = [];  nLoi = [];
for d = 1:goi:numel(dong)
    buf = [buf; dong(d:min(d+goi-1, end))]; %#ok<AGROW>
    while true
        [slot, buf] = layKhungTuDong(buf, p);
        if isempty(slot), break; end
        Y = ofdmDemod(slot, p);
        x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
        nLoi(end+1) = sum(qamDemod(x, p) ~= bits); %#ok<AGROW>
    end
end
nSlot = numel(nLoi);
end

function testGoiIQ(tc)               % Z1
x = complex(randn(4096, 1), randn(4096, 1));
b = goiIQ(x);
verifyClass(tc, b, 'uint8');
verifyEqual(tc, numel(b), 8*4096);
f = typecast(b(:), 'single');        % Windows/x86 là little-endian
verifyEqual(tc, f(1:4), single([real(x(1)); imag(x(1)); real(x(2)); imag(x(2))]));
verifyEqual(tc, moGoiIQ(b), x, 'AbsTol', 1e-6 * max(abs(x)));
verifyClass(tc, moGoiIQ(b), 'double');
end

function testCFOLienTuc(tc)          % Z2
x = complex(randn(10000, 1), randn(10000, 1));  a = 3333;
k = struct('fs', 7.68e6, 'cfoHz', 12345);
ca = kenhTruyen(x, k);
k1 = k;  k1.n0 = 0;   k2 = k;  k2.n0 = a;
verifyEqual(tc, [kenhTruyen(x(1:a), k1); kenhTruyen(x(a+1:end), k2)], ca, 'AbsTol', 1e-12);
end

function testChuaDu(tc)              % Z3
p = themDMRS(nrParams(), 1);
buf = complex(randn(2*8228 - 1, 1), randn(2*8228 - 1, 1));
[slot, conLai] = layKhungTuDong(buf, p);
verifyEmpty(tc, slot);
verifyEqual(tc, conLai, buf);
end

function testBatThuSau(tc)           % Z4
rng(91);
for lan = 1:5
    k = struct('fs', 7.68e6, 'cfoHz', (2*rand - 1) * 14e3);
    [dong, bits, p] = taoDong(6, k);
    dong = dong(randi([1 8228]) : end);          % máy thu bật giữa chừng
    [nLoi, nSlot] = giaiDong(dong, bits, p, 4096);
    verifyGreaterThanOrEqual(tc, nSlot, 4);
    verifyEqual(tc, nLoi, zeros(1, nSlot));
end
end

function testNhieu(tc)               % Z5
rng(92);
k = struct('fs', 7.68e6, 'cfoHz', 9e3, 'snrdB', 12);
[dong, bits, p] = taoDong(20, k);
[nLoi, nSlot] = giaiDong(dong(5000:end), bits, p, 4096);
berDong = sum(nLoi) / (nSlot * numel(bits));
% Tham chiếu: cùng SNR, không CFO, vị trí khung biết trước.
nRef = 0;
for s = 1:20
    rx = kenhTruyen(chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p), struct('snrdB', 12));
    Y = ofdmDemod(catKhung(rx, 549, p), p);
    nRef = nRef + sum(qamDemod(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p) ~= bits);
end
berRef = nRef / (20 * numel(bits));
verifyGreaterThan(tc, berRef, 0);
verifyLessThanOrEqual(tc, berDong, 2 * berRef);
end

function testZMQThat(tc)             % Z6
zmq = py.importlib.import_module('zmq');
ctx = zmq.Context();
pub = ctx.socket(zmq.PUB);  pub.bind('tcp://127.0.0.1:5599');
sub = ctx.socket(zmq.SUB);  sub.connect('tcp://127.0.0.1:5599');
sub.setsockopt(zmq.SUBSCRIBE, py.bytes(uint8([])));
sub.setsockopt(zmq.RCVTIMEO, int32(2000));
donDep = onCleanup(@() ctx.destroy(int32(0)));
pause(0.5);                          % PUB/SUB: chờ SUB kết nối xong, gói gửi trước đó bị bỏ
gui = cell(20, 1);  nhan = cell(20, 1);
for i = 1:20
    gui{i} = goiIQ(complex(randn(4096, 1), randn(4096, 1)));
    pub.send(py.bytes(gui{i}));
end
for i = 1:20
    nhan{i} = uint8(sub.recv());
end
for i = 1:20
    verifyEqual(tc, nhan{i}(:), gui{i}(:));
end
end
