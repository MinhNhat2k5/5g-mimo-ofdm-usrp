% ghi_tx_mimo.m  Bước 4b - ghi file phát MIMO 2x2 cho hai bo N210 (tx0.dat -> bo 1, tx1.dat -> bo 2).
% Chạy trên Windows; chép hai file .dat sang máy Ubuntu. Hai bo phát cùng lúc, cùng nhịp, ở 144 MHz.
% Tham số đặt trước khi chạy được, ví dụ:  modOrder = 16; hauTo = '_16qam'; run('ghi_tx_mimo.m')
%   modOrder   4 (QPSK, mặc định) hoặc 16 (16QAM)
%   gPhat      biên độ phát (H1). Mặc định 1/sqrt(2): mạnh hơn bản cũ (0.5) đúng 3 dB
%   soLanPAPR  số lần cắt đỉnh + lọc (H2). Mặc định 0 = tắt. Thử: gPhat = 0.85; soLanPAPR = 2;
%   hauTo      hậu tố tên file (H3), ví dụ '_16qam' -> tx0_16qam.dat, tx1_16qam.dat, mimo_ref_16qam.mat
%   maKenh     true = mã LDPC (H4) bằng nrDLSCH, tocDoMa là tốc độ mã (mặc định 0.5)
%   nLap, nLang, thuMuc  như cũ

goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % lùi 3 cấp về gốc project
run(fullfile(goc, 'startup.m'));
if ~exist('modOrder', 'var'),  modOrder = 4;      end   % 4 = QPSK, 16 = 16QAM
if ~exist('nLap', 'var'),      nLap = 20;         end   % số khung trong file
if ~exist('nLang', 'var'),     nLang = 76923;     end   % 9.2 ms lặng đầu ở 100/12 MS/s
if ~exist('thuMuc', 'var'),    thuMuc = fullfile(goc, '05_du-lieu', 'iq-tho'); end
% H1: mỗi bo có DAC riêng, nên hệ số 1/sqrt(2) của taoKhung (để so công bằng với SISO trong mô phỏng)
% làm mỗi anten yếu đi 3 dB vô ích. gPhat = 1/sqrt(2) bù đúng phần đó: mỗi anten mạnh như SISO
% với g = 0.5. Mẫu bị cắt khoảng 0.014% (< ngưỡng 0.1% của nhóm). Không sửa nrParams: bước cũ dùng 0.5.
if ~exist('gPhat', 'var'),     gPhat = 1/sqrt(2); end
if ~exist('soLanPAPR', 'var'), soLanPAPR = 0;     end   % H2, tắt mặc định (xem testplan)
if ~exist('hauTo', 'var'),     hauTo = '';        end   % H3
if ~exist('maKenh', 'var'),    maKenh = false;    end   % H4
if ~exist('tocDoMa', 'var'),   tocDoMa = 0.5;     end

% 1) Một khung 2 lớp, payload cố định (seed 1). Nửa đầu bits là lớp 1, nửa sau là lớp 2.
p = themDMRS(nrParams('modOrder', modOrder, 'preambleMoiAnten', true, ...
    'gPhat', gPhat, 'soLanPAPR', soLanPAPR), 2);
if maKenh
    % bits là bit ĐÃ mã (máy thu vẫn tính BER thô trên đó như cũ); bit thông tin nằm trong ldpc.tb.
    [bits, ldpc] = maHoaLDPC(p, tocDoMa, 1);
else
    rng(1);  bits = randi([0 1], p.nData*p.nLop*log2(modOrder), 1);
end
khung = chuanHoaPhat(taoKhung(giamPAPR(chenDMRS(qamMod(bits, p), p), p), p), p);

% 2) Lặp khung thành dòng phát, mỗi cột một anten; đã cắt ±1 như DAC.
[x, nCat] = taoDongPhat(khung, nLap, nLang);
dinh = max(abs([real(x(:)); imag(x(:))]));
assert(dinh <= 1, 'Đỉnh I/Q %.3f > 1: giảm p.gPhat.', dinh);   % không gửi mẫu vượt ±1 sang bo
tiLeCat = nCat / (2*numel(x) - 2*nLang*p.nLop);                 % tính trên phần có tín hiệu
if tiLeCat > 1e-3
    warning('ghi_tx_mimo:catNhieu', '%.2f%% giá trị I/Q bị cắt (> 0.1%%): giảm gPhat hoặc bật soLanPAPR.', ...
        100*tiLeCat);
end

% 3) Mỗi anten một file vì mỗi bo chỉ có một kênh phát.
for i = 1:p.nLop
    ghiFileIQ(fullfile(thuMuc, sprintf('tx%d%s.dat', i-1, hauTo)), x(:, i));
end
% Tham chiếu cho máy thu (bit gốc, cấu hình). Máy thu thật không có; chỉ để đo BER/EVM.
fileRef = fullfile(thuMuc, ['mimo_ref' hauTo '.mat']);
save(fileRef, 'p', 'bits', 'modOrder', 'nLap', 'nLang');
if maKenh
    save(fileRef, 'ldpc', '-append');          % chỉ thêm khi có mã kênh: bộ không mã giữ nguyên như cũ
end
fprintf(['Đã ghi tx0%s.dat, tx1%s.dat: mỗi file %d mẫu (%.1f ms ở 100/12 MS/s), %d khung, ' ...
    'gPhat %.3f, đỉnh I/Q %.3f, %d giá trị bị cắt ±1 (%.3f%%)\n'], hauTo, hauTo, ...
    size(x, 1), size(x, 1)/(100e6/12)*1e3, nLap, p.gPhat, dinh, nCat, 100*tiLeCat);
fprintf('RMS mỗi anten (phần có tín hiệu): %.4f | %.4f\n', rms(x(nLang+1:end, :)));
if maKenh
    fprintf('LDPC: tốc độ mã %.2f, %d bit thông tin / slot, %d bit kênh / slot.\n', ...
        ldpc.tocDo, ldpc.tbs, numel(bits));
end
% Xoá các lựa chọn vừa dùng: chạy lại không kèm lựa chọn thì quay về bộ mặc định (QPSK, không hậu tố),
% thay vì lặng lẽ dùng lại modOrder/hauTo của lần trước và ghi đè nhầm bộ file.
clear modOrder gPhat soLanPAPR hauTo maKenh tocDoMa
