% ghi_tx_file.m  Bước 4 - ghi file phát tx.dat cho GNU Radio (File Source -> UHD: USRP Sink).
% Chạy trên Windows; chép 05_du-lieu/iq-tho/tx.dat sang máy Ubuntu.
% GNU Radio: kiểu complex, samp_rate = 100e6/12, File Source để Repeat = Yes.
% Tham số đặt trước khi chạy được, ví dụ:  modOrder = 16; run('ghi_tx_file.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % lùi 3 cấp về gốc project
run(fullfile(goc, 'startup.m'));
if ~exist('modOrder', 'var'), modOrder = 4;      end   % 4 = QPSK, 16 = 16QAM
if ~exist('nLap', 'var'),     nLap = 20;         end   % số khung trong file
if ~exist('nLang', 'var'),    nLang = 76923;     end   % 9.2 ms lặng đầu ở 100/12 MS/s

% Khung như bước 2e: payload cố định (seed 1), co g = 0.5 để |I|, |Q| <= 1 (DAC của bo).
p = themDMRS(nrParams('modOrder', modOrder), 1);
rng(1);  bits = randi([0 1], p.nData*log2(modOrder), 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);
[x, nCat] = taoDongPhat(khung, nLap, nLang);   % đã cắt ±1 như DAC

% Kiểm lại: không bao giờ gửi mẫu vượt ±1 sang bo.
dinh = max(abs([real(x); imag(x)]));
assert(dinh <= 1, 'Đỉnh I/Q %.3f > 1: giảm p.gPhat.', dinh);

thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho');
ghiFileIQ(fullfile(thuMuc, 'tx.dat'), x);
% Tham chiếu cho thu_file.m (bit gốc, cấu hình). Máy thu thật không có; chỉ để đo BER/EVM.
save(fullfile(thuMuc, 'tx_ref.mat'), 'p', 'bits', 'modOrder', 'nLap', 'nLang');
fprintf('Đã ghi tx.dat: %d mẫu (%.1f ms ở 100/12 MS/s), %d khung, đỉnh I/Q %.3f, %d giá trị bị cắt ±1\n', ...
    numel(x), numel(x)/(100e6/12)*1e3, nLap, dinh, nCat);
