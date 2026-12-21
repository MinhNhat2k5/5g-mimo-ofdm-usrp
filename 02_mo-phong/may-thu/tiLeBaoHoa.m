function bh = tiLeBaoHoa(rx)
% tiLeBaoHoa  Tỉ lệ mẫu thu có max(|I|, |Q|) >= 0.99: ADC của bo bão hoà (gain RX quá cao).
%   bh = tiLeBaoHoa(rx)
% Vì sao cần: bão hoà làm méo chòm sao giống nhiễu, không có lỗi nào báo; phải tự kiểm.
bh = mean(max(abs(real(rx(:))), abs(imag(rx(:)))) >= 0.99);
end
