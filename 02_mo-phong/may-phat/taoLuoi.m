function grid = taoLuoi(sym, p)
% taoLuoi  Xếp vector ký hiệu lên lưới tài nguyên nSC x nSym (tần số x thời gian).
% Điền theo cột: hết 288 sóng mang con của symbol 1 rồi mới sang symbol 2.
canCo = p.nSC * p.nSym;
if numel(sym) ~= canCo
    error('taoLuoi:soKyHieu', 'Cần %d ký hiệu, nhận %d.', canCo, numel(sym));
end
grid = reshape(sym, p.nSC, p.nSym);
end
