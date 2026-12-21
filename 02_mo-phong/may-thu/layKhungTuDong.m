function [slot, conLai, nBo] = layKhungTuDong(buf, p, nguong)
% layKhungTuDong  Tìm và cắt một slot từ dòng mẫu thu liên tục (bước 3, T3).
%   [slot, conLai, nBo] = layKhungTuDong(buf, p, nguong)
%   buf   : các mẫu đã nhận, nối liền, [nMau x nRx] (bước 4c: mỗi cột một anten thu)
%   nguong: ngưỡng đỉnh tương quan chuẩn hoá để loại đoạn chỉ có nhiễu (mặc định p.nguongPreamble)
%   slot  : [7680 x nRx], mẫu của một slot đã bù CFO; [] nếu chưa lấy được
%   conLai: phần buf giữ lại cho lần gọi sau
%   nBo   : số đoạn chỉ có nhiễu (không có preamble hợp lệ) đã bỏ qua
% Vì sao đợi đủ 2 khung: khung nối sát nhau, cửa sổ dài 2 khung chắc chắn chứa trọn
% một preamble + slot dù máy thu bật ở bất kỳ đâu.
% Mọi anten thu dùng chung một vị trí và một CFO: các bo chung nhịp và bắt đầu ghi cùng lúc.
if nargin < 3
    if isfield(p, 'nguongPreamble'), nguong = p.nguongPreamble; else, nguong = 0.15; end
end
nPre   = numel(taoPreamble(p));
nKhung = nPre + p.nSym*p.Nfft + sum(p.cpLen);   % 548 + 7680
nSlot  = nKhung - nPre;
slot = [];  conLai = buf;  nBo = 0;

while size(conLai, 1) >= 2*nKhung               % đếm hàng: numel sẽ đếm gấp nRx lần
    % Tìm preamble trong cửa sổ dài 1 khung + (preamble - 1) mẫu: khung lặp chu kỳ nKhung nên cửa sổ
    % này chứa trọn ĐÚNG MỘT preamble. Cửa sổ 2 khung có thể chứa hai preamble giống hệt, dongBoCFO
    % chọn cái sau và bỏ qua một khung (test Z4). Slot của preamble này kết thúc trước mẫu 2*nKhung.
    cuaSo = conLai(1 : 2*nKhung - nSlot - 1, :);
    [viTri, fHat, dinh] = dongBoCFO(cuaSo, p);

    % Bẫy mép cửa sổ: nếu preamble nằm vắt ngang mép phải cuaSo, nửa đầu ZC có thể tạo đỉnh
    % giả lệch ~256 mẫu. Mở rộng vùng kiểm tra sang phải để bắt trọn preamble thật nếu có.
    if dinh >= nguong && viTri > size(cuaSo, 1) - nPre
        dauKT  = max(1, viTri - nPre - 256);
        cuoiKT = min(size(conLai, 1), viTri + nPre + 256);
        [vMoi, fMoi, dMoi] = dongBoCFO(conLai(dauKT:cuoiKT, :), p);
        viTri = dauKT + vMoi - 1;  fHat = fMoi;  dinh = dMoi;
    end

    if dinh < nguong
        % Đoạn đầu chỉ có nhiễu (khoảng lặng giữa các vòng phát): bỏ nKhung mẫu để giữ lại
        % (nPre - 1) mẫu cuối cuaSo, tránh cắt ngang preamble nằm sát biên phải cuaSo.
        nBo = nBo + 1;
        conLai = conLai(nKhung + 1 : end, :);
        continue
    end

    if viTri + nSlot - 1 > size(conLai, 1)
        % Bắt được preamble của khung nằm sát cuối: slot chưa về đủ. Giữ từ đầu preamble, chờ thêm.
        conLai = conLai(max(viTri - nPre, 1) : end, :);
        return
    end
    % Bù CFO từ đầu buf tới hết slot (slot có thể vượt cửa sổ 2 khung), rồi cắt slot.
    % Pha gốc tuỳ ý: LS coi là một phần của H.
    doan = buCFO(conLai(1 : viTri + nSlot - 1, :), fHat, p.fs);
    slot = doan(viTri : end, :);
    conLai = conLai(viTri + nSlot : end, :);
    return
end
end
