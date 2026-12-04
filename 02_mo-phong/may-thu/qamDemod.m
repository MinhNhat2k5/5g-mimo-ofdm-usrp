function bits = qamDemod(sym, p)
% qamDemod  Điểm QAM -> bit, quyết định cứng (chọn điểm gần nhất). Ngược với qamMod.
bits = qamdemod(sym(:), p.modOrder, 'OutputType', 'bit', 'UnitAveragePower', true);
end
