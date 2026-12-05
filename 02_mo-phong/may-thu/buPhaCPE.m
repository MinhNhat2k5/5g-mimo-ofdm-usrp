function y = buPhaCPE(x, p)
% buPhaCPE  Bù pha trôi theo symbol do CFO còn dư, sau cân bằng (bước 2d).
%   y = buPhaCPE(x, p)   x: ô dữ liệu sau canBang, cùng thứ tự với p.idxData.
% Vì sao cần: CFO dư sau Schmidl-Cox (vài chục đến vài trăm Hz) làm pha tăng đều theo thời gian.
% LS đo kênh ở symbol DMRS nên pha ở đó đúng (góc 0); các symbol xa dần lệch a*(l - lDMRS).
% Vì sao bám từ symbol DMRS ra hai phía, không đo độc lập từng symbol: đo độc lập chỉ đúng khi
% góc < pi/4 (QPSK), mà 200 Hz dư đã trôi ~0.9 rad ở symbol 14 -> quyết định cứng nhận nhầm.
% Bám theo đường thẳng thì mỗi symbol chỉ cần đo phần lệch so với dự đoán, nhỏ hơn nhiều.
% MIMO (bước 2f): x [nData x nLop]; các lớp chịu chung một CFO nên đo góc chung trên mọi lớp.
[~, l] = ind2sub([p.nSC p.nSym], double(p.idxData(:,1)));     % symbol của từng ô dữ liệu
[~, lDMRS] = ind2sub([p.nSC p.nSym], double(p.idxDMRS(1)));   % symbol DMRS (pha tham chiếu)
goc = zeros(p.nSym, 1);
for huong = [1 -1]                                % đi lên rồi đi xuống từ symbol DMRS
    doc = 0;                                      % độ dốc góc / symbol, ước lượng dần
    for lc = lDMRS+huong : huong : (huong > 0)*p.nSym + (huong < 0)*1
        kc = lc - lDMRS;                          % khoảng cách tới symbol DMRS (có dấu)
        duDoan = doc * kc;                        % dự đoán theo đường thẳng qua góc 0 ở DMRS
        o = (l == lc);
        xr = reshape(x(o, :), [], 1) .* exp(-1j*duDoan);   % gộp mọi lớp của symbol lc
        xq = qamMod(qamDemod(xr, p), p);          % điểm QAM gần nhất (quyết định cứng)
        goc(lc) = duDoan + angle(sum(xr .* conj(xq)));   % dự đoán + phần lệch đo được
        doc = goc(lc) / kc;                       % cập nhật độ dốc từ góc mới nhất
    end
end
y = x .* exp(-1j*goc(l));
end
