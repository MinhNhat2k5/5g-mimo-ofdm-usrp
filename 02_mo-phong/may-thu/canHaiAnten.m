function [rxCan, lech, dinh] = canHaiAnten(rx, p, nguong)
% canHaiAnten  Đo và bù lệch thời gian bắt đầu ghi giữa hai file thu MIMO (T1).
%   [rxCan, lech, dinh] = canHaiAnten(rx, p, nguong)
%   rx    : [nMau x nRx], mỗi cột một anten thu
%   nguong: ngưỡng đỉnh tương quan chuẩn hoá (mặc định p.nguongPreamble)
%   rxCan : bản ghi đã căn lại cùng độ dài; cắt bớt đầu cột đến trễ và cuối cột kia
%   lech  : số mẫu rx(:,2) trễ hơn rx(:,1) (âm nếu rx(:,1) trễ hơn)
%   dinh  : [2 x 1] đỉnh tương quan chuẩn hoá đo được trên từng cột anten thu
% Vì sao cần: hai bo nếu bắt đầu ghi lệch quá 3 mẫu sẽ làm pha kênh dốc theo tần số,
% phá vỡ giả thiết kênh phẳng trên cặp ô DMRS (testplan_buoc4c).
if nargin < 3
    if isfield(p, 'nguongPreamble'), nguong = p.nguongPreamble; else, nguong = 0.15; end
end
if size(rx, 2) < 2
    rxCan = rx;  lech = 0;  dinh = [];
    return
end

nPre   = numel(taoPreamble(p));
nKhung = nPre + p.nSym*p.Nfft + sum(p.cpLen);

% Bỏ đoạn lặng đầu bằng quy tắc cộng công suất như giaiDong để đo trên vùng có tín hiệu.
nK = 1000;  nKhoi = floor(size(rx, 1) / nK);
if nKhoi >= 1
    P = mean(reshape(sum(abs(rx(1:nK*nKhoi, :)).^2, 2), nK, nKhoi), 1);
    dau = find(P >= 0.1 * median(P), 1);
    if isempty(dau), dau = 1; end
    dauMau = (dau - 1)*nK + 1;
else
    dauMau = 1;
end
cuoiMau = min(size(rx, 1), dauMau + 2*nKhung - 1);
doan = rx(dauMau:cuoiMau, :);
if size(doan, 1) < nPre
    rxCan = rx;  lech = 0;  dinh = zeros(2, 1);
    return
end

% Bù CFO chung trước rồi tìm vị trí preamble riêng trên từng anten thu.
[~, fHat] = dongBoCFO(doan, p);
doanBu = buCFO(doan, fHat, p.fs);
dinh = zeros(2, 1);
[v1, dinh(1)] = dongBo(doanBu(:, 1), p);
[v2, dinh(2)] = dongBo(doanBu(:, 2), p);

% Nếu preamble mất hoặc quá yếu ở một anten (ví dụ H = [1 -1; 1 1], test R9) thì vị trí
% của anten đó chỉ là nhiễu ngẫu nhiên: không bù, chỉ cảnh báo.
if any(dinh < nguong)
    warning('canHaiAnten:matPreamble', ...
        'Preamble yếu ở một anten (đỉnh %.3f | %.3f < %.2f): không bù lệch giờ.', ...
        dinh(1), dinh(2), nguong);
    rxCan = rx;  lech = 0;
    return
end

% Bọc hiệu vị trí về khoảng [-nKhung/2, nKhung/2 - 1] (+-4114 mẫu) vì hai anten có thể
% bắt vào hai khung liên tiếp giống hệt nhau.
nuaKhung = floor(nKhung / 2);
lech = mod(v2 - v1 + nuaKhung, nKhung) - nuaKhung;
if abs(lech) >= size(rx, 1)
    rxCan = rx;  lech = 0;
    return
end

if lech > 0
    rxCan = [rx(1:end-lech, 1), rx(1+lech:end, 2)];
elseif lech < 0
    d = -lech;
    rxCan = [rx(1+d:end, 1), rx(1:end-d, 2)];
else
    rxCan = rx;
end
end
