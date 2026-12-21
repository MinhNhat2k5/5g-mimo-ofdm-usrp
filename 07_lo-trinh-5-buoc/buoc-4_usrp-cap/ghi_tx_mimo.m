% ghi_tx_mimo.m  Bước 4b - ghi file phát MIMO 2x2 cho hai bo N210 (tx0.dat -> bo 1, tx1.dat -> bo 2).
% Chạy trên Windows; chép hai file .dat sang máy Ubuntu. Hai bo phải phát cùng lúc, cùng nhịp.
% Tham số đặt trước khi chạy được, ví dụ:  modOrder = 16; run('ghi_tx_mimo.m')

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % lùi 3 cấp về gốc project
run(fullfile(goc, 'startup.m'));
if ~exist('modOrder', 'var'), modOrder = 4;      end   % 4 = QPSK, 16 = 16QAM
if ~exist('nLap', 'var'),     nLap = 20;         end   % số khung trong file
if ~exist('nLang', 'var'),    nLang = 76923;     end   % 9.2 ms lặng đầu ở 100/12 MS/s
if ~exist('thuMuc', 'var'),   thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho'); end

% 1) Một khung 2 lớp, payload cố định (seed 1). Nửa đầu bits là lớp 1, nửa sau là lớp 2.
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', true), 2);
rng(1);  bits = randi([0 1], p.nData*p.nLop*log2(modOrder), 1);
khung = chuanHoaPhat(taoKhung(chenDMRS(qamMod(bits, p), p), p), p);

% 2) Lặp khung thành dòng phát, mỗi cột một anten; đã cắt ±1 như DAC.
[x, nCat] = taoDongPhat(khung, nLap, nLang);
dinh = max(abs([real(x(:)); imag(x(:))]));
assert(dinh <= 1, 'Đỉnh I/Q %.3f > 1: giảm p.gPhat.', dinh);   % không gửi mẫu vượt ±1 sang bo

% 3) Mỗi anten một file vì mỗi bo chỉ có một kênh phát.
for i = 1:p.nLop
    ghiFileIQ(fullfile(thuMuc, sprintf('tx%d.dat', i-1)), x(:, i));
end
% Tham chiếu cho máy thu (bit gốc, cấu hình). Máy thu thật không có; chỉ để đo BER/EVM.
save(fullfile(thuMuc, 'mimo_ref.mat'), 'p', 'bits', 'modOrder', 'nLap', 'nLang');
fprintf('Đã ghi tx0.dat, tx1.dat: mỗi file %d mẫu (%.1f ms ở 100/12 MS/s), %d khung, đỉnh I/Q %.3f, %d giá trị bị cắt ±1\n', ...
    size(x, 1), size(x, 1)/(100e6/12)*1e3, nLap, dinh, nCat);
