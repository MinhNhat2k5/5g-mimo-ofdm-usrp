function kq = doiChieuMoPhong(rx, p, bits)
% doiChieuMoPhong  So một bản ghi SISO của bo thật với mô phỏng ở cùng SNR.
%   kq = doiChieuMoPhong(rx, p, bits)   rx: mẫu thu (cột); p, bits: từ tx_ref.mat của file phát
%   kq.snrBo, kq.snrSim : SNR đo bằng doSNR (ô FFT trống) trên bản ghi bo và bản mô phỏng (dB)
%   kq.evmBo, kq.evmSim : EVM trung bình các slot;  kq.berBo, kq.berSim : BER
%   kq.evmScBo, kq.evmScSim : EVM theo từng sóng mang con [p.nSC x 1], gộp mọi slot
%   kq.nSlotBo, kq.nSlotSim : số slot giải được
% Vì sao lấy SNR từ ô trống chứ không suy từ EVM: suy từ EVM thì mô phỏng chắc chắn khớp EVM,
% đối chiếu thành vòng tròn. Ô trống đo nhiễu độc lập với chất lượng giải mã.

% p trong tx_ref.mat cũ có thể thiếu trường thêm vào nrParams sau này: bổ sung giá trị mặc định,
% không ghi đè trường đã có, để khung tạo lại giống hệt file đã phát.
macDinh = themDMRS(nrParams('modOrder', p.modOrder), 1);
for ten = setdiff(fieldnames(macDinh), fieldnames(p)).'
    p.(ten{1}) = macDinh.(ten{1});
end

kqBo = giaiDong(rx, p, bits);
assert(~isempty(kqBo.evm), 'doiChieuMoPhong:khongCoSlot', 'Không giải được slot nào trong bản ghi.');
snrBo = median(kqBo.snrdB);

% --- Bản mô phỏng: đúng khung đã phát (như ghi_tx_file.m), kênh phẳng, nhiễu trắng ---
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
tx = repmat(khung, numel(kqBo.evm) + 1, 1);       % +1 khung: máy thu cần đủ 2 khung ở cuối
% Công suất ô dữ liệu khi không nhiễu, đo đúng chỗ doSNR đo, để chỉnh nhiễu khớp SNR của bo.
[slot, ~] = layKhungTuDong(tx, p);
Y = ofdmDemod(slot, p);
pDuLieu = mean(abs(Y(p.idxData(:, 1))).^2);
n0 = pDuLieu / 10^(snrBo/10);                     % FFT chia sqrt(Nfft) nên nhiễu mỗi ô = nhiễu mỗi mẫu
s = RandStream('mt19937ar', 'Seed', 0);           % cố định: chạy lại ra cùng số
rxSim = tx + sqrt(n0/2) * complex(randn(s, size(tx)), randn(s, size(tx)));
kqSim = giaiDong(rxSim, p, bits);

kq.snrBo  = snrBo;                kq.snrSim  = median(kqSim.snrdB);
kq.evmBo  = mean(kqBo.evm);       kq.evmSim  = mean(kqSim.evm);
kq.berBo  = ber(kqBo, bits);      kq.berSim  = ber(kqSim, bits);
kq.evmScBo = evmTheoSC(kqBo, p, bits);  kq.evmScSim = evmTheoSC(kqSim, p, bits);
kq.nSlotBo = numel(kqBo.evm);     kq.nSlotSim = numel(kqSim.evm);
end

function b = ber(kq, bits)
b = sum(kq.nLoi(:)) / (numel(kq.nLoi) * numel(bits));
end

function e = evmTheoSC(kq, p, bits)
% EVM gộp mọi slot của từng sóng mang con (hàng của lưới), cùng chuẩn hoá với giaiDong.
xGoc = qamMod(bits, p);
[sc, ~] = ind2sub([p.nSC, p.nSym], p.idxData(:, 1));
x = reshape(kq.xSlot(:, 1, :), p.nData, []);
e2 = sum(abs(x - xGoc).^2, 2);                    % cộng qua các slot
e = sqrt(accumarray(sc, e2, [p.nSC 1]) ./ (accumarray(sc, 1, [p.nSC 1]) * size(x, 2)) / mean(abs(xGoc).^2));
end
