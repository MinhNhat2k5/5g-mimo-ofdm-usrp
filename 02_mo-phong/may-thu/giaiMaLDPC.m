function [tbHat, loiKhoi, nVar] = giaiMaLDPC(x, p, ldpc)
% giaiMaLDPC  H4 (phía thu, bản tham chiếu cho T4): giải mã LDPC một slot do maHoaLDPC tạo.
%   [tbHat, loiKhoi, nVar] = giaiMaLDPC(x, p, ldpc)
%   x       : [nData x nLop] ký hiệu đã cân bằng của MỘT slot, cột i = lớp i (kq.xSlot(:,:,s))
%   ldpc    : cấu hình lưu trong mimo_ref.mat
%   tbHat   : bit thông tin giải được [tbs x 1]
%   loiKhoi : true nếu CRC sai (khối hỏng)
%   nVar    : [nSC x nLop] phương sai nhiễu ước lượng theo từng sóng mang con, từng lớp
% Vì sao giải mềm: LDPC sửa lỗi tốt hơn nhiều khi biết bit nào chắc, bit nào không. LLR tính bằng
% qamdemod (cùng ánh xạ Gray với qamMod), quy ước log(P0/P1) giống nrSymbolDemodulate.
% Vì sao nhiễu theo từng sóng mang con, không một số cho cả lớp: sau ZF, nhiễu ở mỗi sóng mang con
% nhân với [(H'H)^-1]_ii của chính nó. Ở vài sóng mang con, ước lượng kênh có nhiễu làm H gần suy biến,
% ZF khuếch đại nhiễu rất lớn; nếu coi mọi ô cùng mức nhiễu thì các ô đó cho LLR rất lớn mà sai dấu,
% và LDPC hỏng cả khối. Đo (19/12/2026, SNR 12 dB, BER thô 2%): một số cho cả lớp thì 1/9 slot sai CRC
% (slot đó EVM 71-83% vì vài ô vọt ra rất xa); theo từng sóng mang con thì 0 slot sai.
% Nhiễu đo kiểu quyết định cứng (khoảng cách tới điểm chòm sao gần nhất) trên 13 symbol dữ liệu cùng
% sóng mang con, rồi lấy trung bình trượt 5 sóng mang con cho bớt dao động. Không cần bit gốc,
% nên dùng được trên bo thật.
nLop = size(x, 2);
nBit = log2(p.modOrder);
nSymDL = size(x, 1) / p.nSC;                      % 13 symbol dữ liệu mỗi slot
llr = zeros(size(x, 1) * nBit, nLop);
nVar = zeros(p.nSC, nLop);
for i = 1:nLop
    gan = qamMod(qamDemod(x(:, i), p), p);
    e2 = reshape(abs(x(:, i) - gan).^2, p.nSC, nSymDL);   % ô dữ liệu xếp theo sóng mang con trước
    nVar(:, i) = max(movmean(mean(e2, 2), 5), 1e-4);      % chặn dưới: không nhiễu thì LLR vẫn hữu hạn
    % approxllr tỉ lệ đúng với 1/nVar, nên tính với nVar = 1 rồi chia cho nVar của từng ô.
    l1 = qamdemod(x(:, i), p.modOrder, 'OutputType', 'approxllr', 'UnitAveragePower', true, ...
        'NoiseVariance', 1);
    nVarO = repmat(nVar(:, i), nSymDL, 1);                % nVar của từng ô, cùng thứ tự với x(:, i)
    llr(:, i) = reshape(reshape(l1, nBit, []) ./ nVarO.', [], 1);
end
% Bộ giải mới cho mỗi slot: không cộng dồn bộ đệm mềm giữa các slot (mỗi slot là dữ liệu mới).
dec = nrDLSCHDecoder('MultipleHARQProcesses', false, 'TargetCodeRate', ldpc.tocDo, ...
    'TransportBlockLength', ldpc.tbs);
[tbHat, loiKhoi] = dec(llr(:), ldpc.dieuChe, nLop, ldpc.rv);   % llr(:): lớp 1 rồi lớp 2, như cw
tbHat = double(tbHat);
end
