function kq = giaiDong(rx, p, bits)
% giaiDong  Giải mọi slot trọn vẹn trong một bản ghi dài (file thu từ bo, bước 4).
%   kq = giaiDong(rx, p, bits)
%   kq.nLoi : bit lỗi mỗi slot      kq.evm : EVM rms mỗi slot (so với ký hiệu gốc)
%   kq.x    : ký hiệu đã cân bằng của slot cuối (để vẽ chòm sao)
% Dùng lại layKhungTuDong của bước 3: bản ghi chỉ là một "gói" rất dài.
xGoc = qamMod(bits, p);
kq = struct('nLoi', [], 'evm', [], 'x', []);
% Bỏ đoạn lặng đầu bản ghi (10 ms lặng của file phát, hoặc bo ghi trước khi bên phát chạy):
% đồng bộ trên đoạn chỉ có nhiễu sẽ cắt ra slot rác và có thể nuốt mất khung thật.
% Khối 1000 mẫu đầu tiên có công suất >= 10% trung vị các khối là nơi tín hiệu bắt đầu.
nK = 1000;  nKhoi = floor(numel(rx) / nK);
P = mean(abs(reshape(rx(1:nK*nKhoi), nK, nKhoi)).^2, 1);
dau = find(P >= 0.1 * median(P), 1);
if isempty(dau), dau = 1; end
buf = rx((dau - 1)*nK + 1 : end);
buf = buf(:);
while true
    [slot, buf] = layKhungTuDong(buf, p);
    if isempty(slot), break; end
    Y = ofdmDemod(slot, p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, 'ZF'), p);
    kq.nLoi(end+1) = sum(qamDemod(x, p) ~= bits);
    kq.evm(end+1)  = sqrt(mean(abs(x - xGoc).^2) / mean(abs(xGoc).^2));
    kq.x = x;
end
end
