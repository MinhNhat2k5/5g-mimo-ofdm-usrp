function kq = giaiDong(rx, p, bits)
% giaiDong  Giải mọi slot trọn vẹn trong một bản ghi dài (file thu từ bo, bước 4).
%   kq = giaiDong(rx, p, bits)
%   rx      : [nMau x nRx], mỗi cột một anten thu (SISO: 1 cột)
%   kq.nLoi : [nLop x nSlot] bit lỗi từng lớp, từng slot
%   kq.evm  : [nLop x nSlot] EVM rms từng lớp (so với ký hiệu gốc)
%   kq.x    : [nData x nLop] ký hiệu đã cân bằng của slot cuối (để vẽ chòm sao)
%   kq.xSlot: [nData x nLop x nSlot] ký hiệu đã cân bằng của mọi slot (H4: giải mã LDPC từng slot)
%   kq.condH: [1 x nSlot] trung vị cond(H) theo sóng mang con; gần 1 là dễ tách hai luồng
%   kq.H    : [nRx x nLop] biên độ rms từng đường kênh của slot cuối, H(r,t): anten phát t -> thu r
%   kq.snrdB: [nRx x nSlot] SNR đo từ ô FFT trống (xem doSNR)
%   kq.nBoQua: số đoạn chỉ có nhiễu (không có preamble hợp lệ) đã bị loại bỏ (T3)
% Dùng lại layKhungTuDong của bước 3: bản ghi chỉ là một "gói" rất dài.
xGoc = reshape(qamMod(bits, p), p.nData, p.nLop);    % cột i = lớp i
kq = struct('nLoi', [], 'evm', [], 'x', [], 'xSlot', zeros(p.nData, p.nLop, 0), 'condH', [], 'H', [], 'snrdB', [], 'nBoQua', 0);
% Bỏ đoạn lặng đầu bản ghi (10 ms lặng của file phát, hoặc bo ghi trước khi bên phát chạy):
% đồng bộ trên đoạn chỉ có nhiễu sẽ cắt ra slot rác và có thể nuốt mất khung thật.
% Khối 1000 mẫu đầu tiên có công suất >= 10% trung vị các khối là nơi tín hiệu bắt đầu.
% Cộng công suất mọi anten thu rồi mới xét, để các cột luôn bị cắt ở cùng một chỗ.
nK = 1000;  nKhoi = floor(size(rx, 1) / nK);
P = mean(reshape(sum(abs(rx(1:nK*nKhoi, :)).^2, 2), nK, nKhoi), 1);
dau = find(P >= 0.1 * median(P), 1);
if isempty(dau), dau = 1; end
buf = rx((dau - 1)*nK + 1 : end, :);
while true
    [slot, buf, nBo] = layKhungTuDong(buf, p);
    kq.nBoQua = kq.nBoQua + nBo;
    if isempty(slot), break; end
    Y = ofdmDemod(slot, p);
    H = uocLuongKenh(Y, p);
    x = buPhaCPE(canBang(Y, H, p, 'ZF'), p);
    loi = reshape(qamDemod(x, p) ~= bits, [], p.nLop);        % cột i = các bit của lớp i
    kq.nLoi(:, end+1) = sum(loi, 1).';
    kq.evm(:, end+1)  = sqrt(mean(abs(x - xGoc).^2, 1) ./ mean(abs(xGoc).^2, 1)).';
    kq.x = x;
    kq.xSlot(:, :, size(kq.nLoi, 2)) = x;
    % H không đổi theo thời gian trong slot nên chỉ xét symbol 1: mỗi sóng mang con một ma trận.
    Hk = permute(H(:, 1, :, :), [3 4 1 2]);                   % [nRx x nLop x nSC]
    s = pagesvd(Hk);                                          % giá trị kỳ dị, lớn trước nhỏ sau
    kq.condH(end+1) = median(s(1, 1, :) ./ s(end, 1, :));
    kq.H = sqrt(mean(abs(Hk).^2, 3));
    kq.snrdB(:, end+1) = doSNR(slot, p);
end
end
