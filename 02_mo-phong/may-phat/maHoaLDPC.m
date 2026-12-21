function [cw, ldpc] = maHoaLDPC(p, tocDo, seed)
% maHoaLDPC  H4: tạo khối truyền tải ngẫu nhiên rồi mã LDPC bằng nrDLSCH (5G Toolbox, TS 38.212).
%   [cw, ldpc] = maHoaLDPC(p, tocDo, seed)
%   p     : tham số đã qua themDMRS (dùng nData, nLop, nPRB, modOrder)
%   tocDo : tốc độ mã đích, ví dụ 0.5
%   seed  : seed cho bit thông tin, để chạy lại ra đúng bộ cũ
%   cw    : [nData*nLop*log2(M) x 1] bit đã mã, double 0/1. Đưa thẳng vào qamMod thay cho bit
%           ngẫu nhiên; nửa đầu là lớp 1, nửa sau là lớp 2, đúng quy ước của máy phát hiện có.
%   ldpc  : cấu hình để máy thu giải (giaiMaLDPC): tocDo, tbs, tb (bit gốc), dieuChe, nLop, rv.
% Vì sao một từ mã cho cả hai lớp: NR dùng một codeword cho tới 4 lớp. nrDLSCH đã gồm gắn CRC,
% chia khối, LDPC, rate matching và ghép khối; không có xáo trộn bit (xáo trộn nằm ở nrPDSCH,
% chuỗi của Nhật không dùng), nên máy thu không cần giải xáo trộn.
% Một slot chở đúng một khối truyền tải: mỗi slot giải độc lập, slot hỏng không kéo theo slot khác.
dieuChe = tenDieuChe(p.modOrder);
G = p.nData * p.nLop * log2(p.modOrder);          % số bit kênh chở được trong một slot
nREPerPRB = p.nData / p.nPRB;                     % ô dữ liệu mỗi PRB mỗi lớp (156 với 1 symbol DMRS)
tbs = nrTBS(dieuChe, p.nLop, p.nPRB, nREPerPRB, tocDo);
rng(seed);
tb = randi([0 1], tbs, 1);
enc = nrDLSCH('MultipleHARQProcesses', false, 'TargetCodeRate', tocDo);
setTransportBlock(enc, tb);
rv = 0;                                           % lần phát đầu, không phát lại
cw = double(enc(dieuChe, p.nLop, G, rv));
ldpc = struct('tocDo', tocDo, 'tbs', tbs, 'tb', tb, 'dieuChe', dieuChe, 'nLop', p.nLop, 'rv', rv);
end

function ten = tenDieuChe(M)
switch M
    case 4,  ten = 'QPSK';
    case 16, ten = '16QAM';
    case 64, ten = '64QAM';
    otherwise, error('maHoaLDPC:dieuChe', 'Không hỗ trợ modOrder = %d.', M);
end
end
