function [tbHat, loiKhoi, nVar] = giaiMaLDPC(x, p, ldpc)
% giaiMaLDPC  H4 (phía thu, bản tham chiếu cho T4): giải mã LDPC một slot do maHoaLDPC tạo.
%   [tbHat, loiKhoi, nVar] = giaiMaLDPC(x, p, ldpc)
%   x       : [nData x nLop] ký hiệu đã cân bằng của MỘT slot, cột i = lớp i (kq.xSlot(:,:,s))
%   ldpc    : cấu hình lưu trong mimo_ref.mat
%   tbHat   : bit thông tin giải được [tbs x 1]
%   loiKhoi : true nếu CRC sai (khối hỏng)
%   nVar    : phương sai nhiễu ước lượng của từng lớp
% Vì sao giải mềm: LDPC sửa lỗi tốt hơn nhiều khi biết bit nào chắc, bit nào không. LLR tính bằng
% qamdemod (cùng ánh xạ Gray với qamMod), quy ước log(P0/P1) giống nrSymbolDemodulate.
% Vì sao ước lượng nhiễu theo từng lớp: sau ZF hai lớp có nhiễu khác nhau (đường chéo (H'H)^-1).
% nVar đo theo kiểu quyết định cứng (khoảng cách tới điểm chòm sao gần nhất), không cần bit gốc,
% nên dùng được trên bo thật. Ở SNR thấp số đo hơi nhỏ hơn thật, chỉ làm LLR hơi tự tin.
nLop = size(x, 2);
nBit = log2(p.modOrder);
llr = zeros(size(x, 1) * nBit, nLop);
nVar = zeros(1, nLop);
for i = 1:nLop
    gan = qamMod(qamDemod(x(:, i), p), p);
    nVar(i) = max(mean(abs(x(:, i) - gan).^2), 1e-4);     % chặn dưới: không nhiễu thì LLR vẫn hữu hạn
    llr(:, i) = qamdemod(x(:, i), p.modOrder, 'OutputType', 'approxllr', ...
        'UnitAveragePower', true, 'NoiseVariance', nVar(i));
end
% Bộ giải mới cho mỗi slot: không cộng dồn bộ đệm mềm giữa các slot (mỗi slot là dữ liệu mới).
dec = nrDLSCHDecoder('MultipleHARQProcesses', false, 'TargetCodeRate', ldpc.tocDo, ...
    'TransportBlockLength', ldpc.tbs);
[tbHat, loiKhoi] = dec(llr(:), ldpc.dieuChe, nLop, ldpc.rv);   % llr(:): lớp 1 rồi lớp 2, như cw
tbHat = double(tbHat);
end
