function p = themDMRS(p, nLop)
% themDMRS  Thêm vị trí và giá trị DMRS theo chuẩn NR vào struct tham số p.
%   p = themDMRS(p, nLop)   nLop = số lớp (layer) phát song song: 1 (SISO) hoặc 2 (MIMO 2x2)
% Trường thêm vào:
%   p.nLop    số lớp
%   p.idxDMRS chỉ số ô DMRS trong lưới [nSC x nSym x nLop], mỗi cột một lớp
%   p.symDMRS giá trị DMRS đã biết, cùng kích thước idxDMRS
%   p.idxData chỉ số ô dữ liệu, mỗi cột một lớp
%   p.nData   số ô dữ liệu mỗi lớp
% Vì sao dùng 5G Toolbox: vị trí và chuỗi DMRS (chuỗi Gold, OCC giữa các cổng) phải
% đúng TS 38.211 mục 7.4.1.1; dùng hàm chuẩn của MathWorks thay vì tự viết lại.

% Lưới 24 PRB, 15 kHz: khớp nSC = 288 của nrParams. Hàng 1 = tần số thấp nhất, giống taoLuoi.
car = nrCarrierConfig('NSizeGrid', p.nPRB, 'SubcarrierSpacing', p.scs/1e3);

% PDSCH chiếm cả 24 PRB, cả 14 symbol, mapping type A.
pd = nrPDSCHConfig('NumLayers', nLop, 'PRBSet', 0:p.nPRB-1, ...
    'SymbolAllocation', [0 p.nSym], 'MappingType', 'A');
pd.DMRS.DMRSConfigurationType  = 1;   % type 1: cách 1 sóng mang con 1 ô (comb-2)
pd.DMRS.DMRSTypeAPosition      = 2;   % pos2: symbol 2 đếm từ 0 = symbol 3 đếm từ 1
pd.DMRS.DMRSAdditionalPosition = 0;   % kênh tĩnh trong slot nên 1 symbol DMRS là đủ
pd.DMRS.DMRSLength             = 1;   % DMRS 1 symbol
pd.DMRS.NumCDMGroupsWithoutData = 2;  % mặc định chuẩn: cả symbol DMRS không chở dữ liệu

p.nLop    = nLop;

% Lùi cửa sổ FFT 8 mẫu vào CP. Vì sao: kênh đa đường có tap trải từ khoảng -7 đến +15 mẫu
% (bộ lọc nội suy của kênh có phần đuôi trước). Đọc sớm 8 mẫu thì mọi tap rơi vào CP (36 mẫu),
% không có rò từ symbol sau. Lùi cửa sổ chỉ làm quay pha tuyến tính theo tần số,
% và ước lượng kênh từ DMRS tự bù phần quay này.
p.luiFFT  = 8;
p.idxDMRS = double(nrPDSCHDMRSIndices(car, pd));
p.symDMRS = nrPDSCHDMRS(car, pd);
p.idxData = double(nrPDSCHIndices(car, pd));
p.nData   = size(p.idxData, 1);
end
