function pre = taoPreamble(p)
% taoPreamble  Đoạn mở đầu khung, để máy thu tìm khung (bước 2c) và đo lệch tần số (bước 2d).
%   pre = taoPreamble(p)   pre: [548 x 1] = [CP 36 mẫu; z; z], z là Zadoff-Chu dài 256.
% Vì sao Zadoff-Chu: biên độ không đổi (không làm bo bị quá biên độ) và tự tương quan vòng
% bằng 0 ở mọi độ trễ khác 0, nên đỉnh tương quan rất nhọn, dễ tìm đúng vị trí.
% Vì sao lặp hai lần: hai nửa giống hệt nhau, lệch tần số chỉ làm nửa sau quay pha so với
% nửa trước; đo góc quay đó ra CFO (bước 2d, phương pháp Schmidl-Cox).
L = 256;  u = 25;                             % u nguyên tố cùng nhau với L, để có tính chất ZC
n = (0:L-1).';
z = exp(-1j*pi*u*n.^2/L);                     % công thức ZC cho L chẵn
% Biên độ 0.75: công suất 0.5625 = 288/512, bằng công suất trung bình mỗi mẫu của slot OFDM,
% để preamble không mạnh hay yếu hơn dữ liệu.
z = sqrt(p.nSC/p.Nfft) * z;
zz = [z; z];
cp = p.cpLen(2);                              % 36 mẫu, như CP thường
pre = [zz(end-cp+1:end); zz];
end
