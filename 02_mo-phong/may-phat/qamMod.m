function sym = qamMod(bits, p)
% qamMod  Gom log2(M) bit thành 1 điểm QAM (mã Gray), công suất trung bình = 1.
% Vì sao chuẩn hoá công suất = 1: để SNR ở bước 2 đúng bằng công suất nhiễu đặt vào.
sym = qammod(bits(:), p.modOrder, 'InputType', 'bit', 'UnitAveragePower', true);
end
