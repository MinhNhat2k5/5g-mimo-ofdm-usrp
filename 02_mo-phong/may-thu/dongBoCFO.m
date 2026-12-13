function [viTri, cfoHz, dinh] = dongBoCFO(rx, p)
% dongBoCFO  Tìm khung và lệch tần số bằng phương pháp Schmidl-Cox (bước 2d).
%   [viTri, cfoHz, dinh] = dongBoCFO(rx, p)
%   viTri: chỉ số mẫu đầu của slot trong rx (như dongBo); cfoHz: CFO ước lượng (Hz);
%   dinh : đỉnh tương quan chuẩn hoá trong [0, 1] từ dongBo sau khi bù CFO.
% Vì sao cần: dongBo của 2c tương quan 512 mẫu với preamble; CFO làm các tích quay pha
% và triệt tiêu nhau (đo: hỏng từ 10 kHz). Ở đây so preamble với CHÍNH NÓ trễ L mẫu:
% CFO làm mọi tích quay cùng một góc 2*pi*f*L/fs, nên không triệt tiêu, và góc đó cho ra f.
L = 256;                                     % độ dài một nửa preamble (z)

% 1) Tương quan giữa hai nửa: tich(n) = conj(r(n)) * r(n+L), cộng trượt L tích liền nhau.
%    filter(ones) là tổng trượt; P(n) là tổng của L tích kết thúc tại n. Nhiều anten: cộng.
r1 = rx(1:end-L, :);  r2 = rx(L+1:end, :);
P = sum(filter(ones(L, 1), 1, conj(r1) .* r2), 2);
E1 = sum(filter(ones(L, 1), 1, abs(r1).^2), 2);  % năng lượng hai cửa sổ, để chuẩn hoá
E2 = sum(filter(ones(L, 1), 1, abs(r2).^2), 2);
% Chia cho E1*E2 (không phải E2^2 như bài báo gốc): theo bất đẳng thức Cauchy-Schwarz M <= 1,
% bằng 1 chỉ khi hai cửa sổ giống hệt nhau. Chia E2^2 thì ở mép preamble M vượt 1 và
% đỉnh lệch khỏi vùng lặp (đo: sai CFO 8 Hz khi không nhiễu).
M = abs(P).^2 ./ (E1.*E2 + eps);                % eps: vùng toàn 0 (chưa có khung) không chia 0
% L-1 mẫu đầu: filter mới cộng được ít hơn L tích (với 1 tích thì M = 1 luôn), bỏ qua.
M(1:L-1) = 0;
% M gần 1 khi hai cửa sổ cùng nằm trong [CP; z; z], gần 0 ở nơi khác (nhiễu, dữ liệu).
[~, nDinh] = max(M);

% 2) CFO từ góc của P tại đỉnh: góc = 2*pi*f*L/fs, đo được duy nhất khi |f| < fs/(2L) = 15 kHz.
cfoHz = angle(P(nDinh)) * p.fs / (2*pi*L);

% 3) Bù CFO rồi tìm vị trí chính xác bằng tương quan với preamble đã biết (như 2c).
%    Sau bù chỉ còn CFO dư vài chục Hz, dongBo không còn bị triệt tiêu.
if nargout > 2
    [viTri, dinh] = dongBo(buCFO(rx, cfoHz, p.fs), p);
else
    viTri = dongBo(buCFO(rx, cfoHz, p.fs), p);
end
end
