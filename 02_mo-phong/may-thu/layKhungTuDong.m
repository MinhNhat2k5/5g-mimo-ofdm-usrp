function [slot, conLai] = layKhungTuDong(buf, p)
% layKhungTuDong  Tìm và cắt một slot từ dòng mẫu thu liên tục (bước 3).
%   [slot, conLai] = layKhungTuDong(buf, p)
%   buf   : các mẫu đã nhận, nối liền, [nMau x nRx] (bước 4c: mỗi cột một anten thu)
%   slot  : [7680 x nRx], mẫu của một slot đã bù CFO; [] nếu chưa lấy được
%   conLai: phần buf giữ lại cho lần gọi sau
% Vì sao đợi đủ 2 khung: khung nối sát nhau, cửa sổ dài 2 khung chắc chắn chứa trọn
% một preamble + slot dù máy thu bật ở bất kỳ đâu.
% Mọi anten thu dùng chung một vị trí và một CFO: các bo chung nhịp và bắt đầu ghi cùng lúc.
nKhung = numel(taoPreamble(p)) + p.nSym*p.Nfft + sum(p.cpLen);   % 548 + 7680
nSlot  = nKhung - numel(taoPreamble(p));
slot = [];  conLai = buf;
if size(buf, 1) < 2*nKhung, return; end          % đếm hàng: numel sẽ đếm gấp nRx lần

% Tìm preamble trong cửa sổ dài 1 khung + (preamble - 1) mẫu: khung lặp chu kỳ nKhung nên cửa sổ
% này chứa trọn ĐÚNG MỘT preamble. Cửa sổ 2 khung có thể chứa hai preamble giống hệt, dongBoCFO
% chọn cái sau và bỏ qua một khung (test Z4). Slot của preamble này kết thúc trước mẫu 2*nKhung.
cuaSo = buf(1 : 2*nKhung - nSlot - 1, :);
[viTri, fHat] = dongBoCFO(cuaSo, p);
if viTri + nSlot - 1 > size(buf, 1)
    % Bắt được preamble của khung nằm sát cuối: slot chưa về đủ. Giữ từ đầu preamble, chờ thêm.
    conLai = buf(max(viTri - (nKhung - nSlot), 1) : end, :);
    return
end
% Bù CFO từ đầu buf tới hết slot (slot có thể vượt cửa sổ 2 khung), rồi cắt slot.
% Pha gốc tuỳ ý: LS coi là một phần của H.
doan = buCFO(buf(1 : viTri + nSlot - 1, :), fHat, p.fs);
slot = doan(viTri : end, :);
conLai = buf(viTri + nSlot : end, :);
end
