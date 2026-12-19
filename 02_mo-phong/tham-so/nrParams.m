function p = nrParams(varargin)
% nrParams  Tham số hệ thống 5G NR dùng chung cho mọi bước.
%   p = nrParams()                  tham số mặc định (QPSK)
%   p = nrParams('modOrder', 16)    ghi đè một trường bất kỳ
% Vì sao gom về một chỗ: mọi hàm đọc từ p, đổi số ở đây là cả hệ thống đổi theo.

% --- Numerology mu = 0 (chuẩn NR, TS 38.211) ---
p.mu    = 0;
p.scs   = 15e3 * 2^p.mu;     % khoảng cách sóng mang con (Hz)
p.Nfft  = 512;               % đủ lớn để chứa 288 sóng mang con + dải bảo vệ
p.fs    = p.Nfft * p.scs;    % 7.68 MS/s

% --- Lưới tài nguyên ---
p.nPRB  = 24;                % 1 PRB = 12 sóng mang con
p.nSC   = 12 * p.nPRB;       % 288 sóng mang con chở dữ liệu (~4.3 MHz)
p.nSym  = 14;                % normal CP: 14 symbol / slot

% --- Cyclic prefix ---
% Chuẩn NR ở Nfft = 2048: CP dài 160 mẫu ở symbol 0 và 7 (mỗi nửa ms), còn lại 144.
% Thu nhỏ theo Nfft/2048 để giữ đúng thời lượng CP.
heSo     = p.Nfft / 2048;
p.cpLen  = 144 * heSo * ones(1, p.nSym);
p.cpLen([1 8]) = 160 * heSo;

% --- Vị trí sóng mang con trong FFT ---
% Nửa âm ở cuối mảng FFT, nửa dương ở đầu; bỏ ô DC (chỉ số 1) vì trên bo
% thật ô DC bị rò sóng mang (LO leakage), đặt dữ liệu ở đó sẽ sai.
nua     = p.nSC / 2;
p.scIdx = [p.Nfft-nua+1 : p.Nfft, 2 : nua+1].';   % hàng 1 của lưới = tần số thấp nhất

% --- Cửa sổ FFT ở máy thu ---
% Số mẫu lùi cửa sổ FFT vào trong CP. Bước 1: 0. Từ bước 2b (có ước lượng kênh) đặt 8 trong themDMRS.
p.luiFFT = 0;

% --- Điều chế ---
p.modOrder = 4;              % 4 = QPSK, 16 = 16QAM

% --- Biên độ phát (bước 2e) ---
% DAC của bo chỉ nhận |I|, |Q| <= 1. Khung chưa co có đỉnh I/Q tới 3.20 (đo 5000 khung 16QAM),
% Co 0.30 thì không bao giờ cắt nhưng mất 10.5 dB SNR; qua TDL-C BER lại tốt hơn khi co ít.
% Nhật chốt 0.5: chỉ ~0.03% mẫu bị cắt (méo không đáng kể), mất 6.0 dB. Chỉ dùng khi gọi chuanHoaPhat.
p.gPhat = 0.5;

% --- Preamble khi phát nhiều anten (bước 4b) ---
% false: chỉ anten 1 (bước 2f). true: mọi anten, dùng cho hai bo thật: anten thu 2 có thể ở xa
% anten phát 1 nên cần nghe được preamble từ anten phát 2. SISO không bị ảnh hưởng.
p.preambleMoiAnten = false;

% --- Ngưỡng phát hiện preamble (T3: loại slot rác) ---
% Đỉnh tương quan chuẩn hoá in [0, 1]. Đo 200 khung CFO +-3 kHz: nhiễu thuần max 0.0250 (1 cột)
% và 0.0162 (2 cột); kênh TDL-C 100 ns SNR 10 dB min 0.1951. Chọn 0.15 (gấp 6x max nhiễu) để
% loại toàn bộ đoạn nhiễu mà không bỏ nhầm khung thật kể cả khi có đa đường.
p.nguongPreamble = 0.15;

% --- Lọc nhiễu ước lượng kênh MIMO (T2) ---
% Số cặp ô DMRS lấy trung bình trượt theo tần số sau khi bỏ dốc pha luiFFT.
% Mặc định 1 để mọi bước mô phỏng cũ và test M5 giữ nguyên; thu_mimo.m đặt 5 (~1.4 dB lợi SNR).
p.soCapLoc = 1;

% --- Giảm đỉnh tín hiệu phát (H2, giamPAPR) ---
% Số lần cắt đỉnh rồi lọc trên phần slot. 0 = tắt, để mọi bước cũ và file phát mặc định giữ nguyên.
% nguongPAPR: mức cắt I, Q tính theo tầm DAC (1 = đúng mức DAC cắt). 0.95 cùng 2 lần lặp cho phép
% nâng gPhat lên 0.85 mà mẫu bị DAC cắt < 0.1% (mô phỏng, xem testplan_nang-cap-may-phat.md).
p.soLanPAPR  = 0;
p.nguongPAPR = 0.95;

% --- Ghi đè theo cặp tên/giá trị ---
for k = 1:2:numel(varargin)
    ten = varargin{k};
    if ~isfield(p, ten)
        error('nrParams:tenSai', 'Không có tham số "%s".', ten);
    end
    p.(ten) = varargin{k+1};
end
end
