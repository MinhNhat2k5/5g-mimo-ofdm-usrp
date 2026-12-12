function kq = motDiemMimo(c)
% motDiemMimo  Chạy một điểm khảo sát MIMO 2x2: máy phát 4b -> kênh + nhiễu -> máy thu (bước 4d).
%   kq = motDiemMimo(c)
%   c.H [2 x 2] kênh phẳng, hoặc c.tdl (như kenhTruyen) kênh đa đường
%   c.snrdB, c.nSlot, c.modOrder (4/16), c.kieu ('ZF'/'MMSE')
%   c.cfoHz: CFO mỗi slot ngẫu nhiên trong +-cfoHz
%   kq.ber, kq.evm [2 x 1] từng lớp; kq.nSaiViTri số khung lệch quá 2 mẫu; kq.snrThat (dB)
% SNR = công suất tín hiệu / nhiễu trên MỘT Ô tại máy thu, trung bình hai anten thu. Không dùng
% k.snrdB của kenhTruyen vì số đó tính theo tín hiệu phát công suất 1, không so được với bo.
p = themDMRS(nrParams('modOrder', c.modOrder, 'preambleMoiAnten', true), 2);
k = struct('fs', p.fs);
doLoiKenh = 4;                                     % tổng |h|^2 của 4 đường; TDL: mỗi đường trung bình 1
if isfield(c, 'tdl'), k.tdl = c.tdl; else, doLoiKenh = sum(abs(c.H(:)).^2); end
% Mỗi lớp phát công suất g^2/2 trên một ô; chia 2 vì lấy trung bình hai anten thu.
sigma2 = (p.gPhat^2/2) * doLoiKenh/2 / 10^(c.snrdB/10);

nLoi = [0; 0];  lechBP = [0; 0];  pTin = 0;  pNhieu = 0;
kq.nSaiViTri = 0;
for s = 1:c.nSlot
    % --- Phát và kênh ---
    bits = randi([0 1], p.nData*2*log2(c.modOrder), 1);
    xGoc = reshape(qamMod(bits, p), [], 2);
    tx = chuanHoaPhat(taoKhung(chenDMRS(xGoc, p), p), p);
    if isfield(c, 'H'), tx = tx * c.H.'; end
    k.treMau = randi([0 2000]);  k.cfoHz = (2*rand - 1) * c.cfoHz;
    sach = kenhTruyen(tx, k);
    nhieu = sqrt(sigma2/2) * complex(randn(size(sach)), randn(size(sach)));

    % --- Thu: các hàm mà giaiDong dùng, thêm lựa chọn MMSE ---
    [viTri, fHat] = dongBoCFO(sach + nhieu, p);
    viTriDung = k.treMau + 549;
    kq.nSaiViTri = kq.nSaiViTri + (abs(viTri - viTriDung) > 2);
    Y = ofdmDemod(catKhung(buCFO(sach + nhieu, fHat, p.fs), viTri, p), p);
    x = buPhaCPE(canBang(Y, uocLuongKenh(Y, p), p, c.kieu, sigma2), p);
    nLoi = nLoi + sum(reshape(qamDemod(x, p) ~= bits, [], 2), 1).';
    lechBP = lechBP + mean(abs(x - xGoc).^2, 1).';   % ký hiệu gốc có công suất trung bình 1

    % --- SNR thật: demod riêng tín hiệu sạch và nhiễu tại đúng vị trí ---
    pTin = pTin + congSuatO(buCFO(sach, k.cfoHz, p.fs), viTriDung, p);
    pNhieu = pNhieu + congSuatO(nhieu, viTriDung, p);
end
kq.ber = nLoi / (c.nSlot * numel(bits)/2);
kq.evm = sqrt(lechBP / c.nSlot);
kq.snrThat = 10*log10(pTin / pNhieu);
end

function P = congSuatO(rx, viTri, p)
% Công suất trung bình trên các ô dữ liệu, trung bình mọi anten thu.
Y = reshape(ofdmDemod(catKhung(rx, viTri, p), p), [], size(rx, 2));
P = mean(abs(Y(p.idxData(:, 1), :)).^2, 'all');
end
