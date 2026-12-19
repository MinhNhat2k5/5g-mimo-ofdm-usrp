function grid = giamPAPR(grid, p, soLan, nguong)
% giamPAPR  H2: giảm đỉnh tín hiệu OFDM bằng cắt đỉnh rồi lọc (clipping and filtering).
%   grid = giamPAPR(grid, p)                  dùng p.soLanPAPR, p.nguongPAPR, p.gPhat
%   grid = giamPAPR(grid, p, soLan, nguong)
%   grid [nSC x nSym x nLop] lấy từ chenDMRS -> cùng kích thước. p phải đã qua themDMRS.
% Mỗi lần lặp, cho từng lớp, từng symbol:
%   lưới -> IFFT -> cắt I, Q ở mức nguong của DAC -> FFT -> chỉ giữ 288 sóng mang con.
% Bước FFT + chỉ giữ 288 ô chính là bộ lọc: phần phổ do cắt tràn ra dải bảo vệ và ô DC bị bỏ.
% Lọc làm đỉnh mọc lại một ít, nên lặp vài lần.
% Sau mỗi lần, mọi ô KHÔNG phải dữ liệu (DMRS, ô trống của symbol DMRS) được trả về giá trị gốc:
% máy thu ước lượng kênh từ DMRS và đo SNR từ ô trống, đổi các ô này thì máy thu sai.
% Preamble không đi qua hàm này (taoKhung ghép sau), nên giữ nguyên.
%
% Vì sao cắt I, Q riêng chứ không cắt theo |s|: DAC của N210 cắt riêng I và Q (xem kenhTruyen,
% k.catDAC). Cắt theo |s| là cắt theo hình tròn nội tiếp, bỏ phí bốn góc của hình vuông DAC.
% Mô phỏng nhanh (kênh phẳng [1 .5; .4 1], CSI biết trước, xem testplan_nang-cap-may-phat.md):
% gPhat 0.85, cắt theo |s| thì vẫn còn 0.15% mẫu bị DAC cắt; cắt I, Q ở 0.95, 2 lần thì còn 0.01%.
% Vì sao mức cắt tính theo DAC: mẫu đưa ra DAC = gPhat/sqrt(nLop) * s (taoKhung chia sqrt(nLop),
% chuanHoaPhat nhân gPhat), nên DAC cắt khi |Re s| hoặc |Im s| > sqrt(nLop)/gPhat.
if nargin < 3, soLan = p.soLanPAPR; end
if nargin < 4, nguong = p.nguongPAPR; end
if soLan == 0, return; end
if ~isfield(p, 'idxData')
    error('giamPAPR:chuaCoDMRS', 'p phải qua themDMRS để biết ô nào là dữ liệu.');
end
nLop = size(grid, 3);
T = nguong * sqrt(nLop) / p.gPhat;           % mức cắt theo đơn vị của s (IFFT unitary)
goc = grid;
for k = 1:soLan
    for i = 1:nLop
        for l = 1:p.nSym
            X = zeros(p.Nfft, 1);
            X(p.scIdx) = grid(:, l, i);
            s = ifft(X) * sqrt(p.Nfft);          % giống ofdmMod, để mức T khớp mẫu phát thật
            s = complex(min(max(real(s), -T), T), min(max(imag(s), -T), T));
            X = fft(s) / sqrt(p.Nfft);
            grid(:, l, i) = X(p.scIdx);
        end
    end
    moi = goc;                                   % chỉ nhận thay đổi ở ô dữ liệu
    moi(p.idxData) = grid(p.idxData);
    grid = moi;
end
end
