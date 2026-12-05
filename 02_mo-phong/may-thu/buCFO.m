function y = buCFO(x, f, fs)
% buCFO  Bù lệch tần số: quay ngược pha mà CFO f (Hz) đã gây ra.
%   y = buCFO(x, f, fs)   x: [nMau x nRx], n đếm từ 0 ở mẫu đầu của x.
% Vì sao n từ 0 giống kênh: để buCFO đúng là phép ngược của CFO trong kenhTruyen (test B1).
% Pha ban đầu lệch bao nhiêu cũng không sao: ước lượng kênh LS coi nó là một phần của H.
n = (0:size(x, 1)-1).';
y = x .* exp(-1j*2*pi*f*n/fs);
end
