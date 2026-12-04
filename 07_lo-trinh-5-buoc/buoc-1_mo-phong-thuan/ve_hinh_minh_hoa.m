% ve_hinh_minh_hoa.m  Vẽ hình minh hoạ cho tài liệu giải thích bước 1.
% Đây KHÔNG phải kết quả mô phỏng: chỉ để giải thích các khái niệm (QAM, lưới, FFT, CP).
% Hình lưu vào tai-lieu/hinh-minh-hoa/ (tài liệu tách riêng khỏi code MATLAB).

clear; close all;
thuMucNay = fileparts(mfilename('fullpath'));
goc = fileparts(fileparts(thuMucNay));
run(fullfile(goc, 'startup.m'));
ra = fullfile(thuMucNay, 'tai-lieu', 'hinh-minh-hoa');
if ~exist(ra, 'dir'), mkdir(ra); end
rng(1);

%% H1, H2 - Chòm sao QPSK và 16QAM kèm nhãn bit (mã Gray)
% Vì sao vẽ: cho thấy mỗi điểm chở bao nhiêu bit, và hai điểm cạnh nhau chỉ khác 1 bit.
for M = [4 16]
    p = nrParams('modOrder', M);
    k = log2(M);
    f = figure('Theme', 'light', 'Position', [100 100 560 520]);
    hold on; grid on; axis equal;
    for so = 0:M-1
        bits = int2bit(so, k);                     % cột k bit, MSB trước
        s = qamMod(bits, p);
        plot(real(s), imag(s), 'o', 'MarkerSize', 9, 'MarkerFaceColor', [0.2 0.45 0.8], 'MarkerEdgeColor', 'none');
        text(real(s), imag(s) + 0.09, sprintf('%d', bits), 'HorizontalAlignment', 'center', 'FontSize', 11);
    end
    xline(0, 'k-'); yline(0, 'k-');
    lim = 1.3; xlim([-lim lim]); ylim([-lim lim]);
    xlabel('I (phần thực)'); ylabel('Q (phần ảo)');
    title(sprintf('Chòm sao %s: mỗi điểm chở %d bit', tenDC(M), k));
    exportgraphics(f, fullfile(ra, sprintf('h%d_chom-sao_%s.png', 1 + (M==16), lower(tenDC(M)))), 'Resolution', 150);
end

%% H3 - Vị trí 288 sóng mang con trong FFT 512 ô
% Vì sao vẽ: giải thích p.scIdx - dữ liệu ở hai đầu mảng FFT, ô DC và dải giữa để trống.
p = nrParams();
f = figure('Theme', 'light', 'Position', [100 100 900 330]);
loai = zeros(1, p.Nfft);                 % 0 = trống (dải bảo vệ)
loai(p.scIdx) = 1;                       % 1 = chở dữ liệu
loai(1) = 2;                             % 2 = ô DC
imagesc(1:p.Nfft, 1, loai); colormap([0.88 0.88 0.88; 0.2 0.45 0.8; 0.85 0.2 0.2]);
clim([0 2]); yticks([]);
xlabel('Chỉ số ô trong mảng FFT (MATLAB đếm từ 1)');
title('Mảng FFT 512 ô: xanh = 288 sóng mang con dữ liệu, đỏ = DC (ô 1), xám = trống');
text(72, 1, {'144 ô tần số dương', '(ô 2..145)'}, 'HorizontalAlignment', 'center', 'Color', 'w', 'FontWeight', 'bold');
text(440, 1, {'144 ô tần số âm', '(ô 369..512)'}, 'HorizontalAlignment', 'center', 'Color', 'w', 'FontWeight', 'bold');
text(257, 1, {'224 ô trống', '= dải bảo vệ', '(tần số cao nhất)'}, 'HorizontalAlignment', 'center');
exportgraphics(f, fullfile(ra, 'h3_vi-tri-song-mang-con.png'), 'Resolution', 150);

%% H4 - Cùng mảng đó sau fftshift: nhìn như phổ thật
% Vì sao vẽ: FFT xếp tần số âm ở cuối mảng; fftshift đưa về thứ tự -fs/2 .. +fs/2 quen thuộc.
f = figure('Theme', 'light', 'Position', [100 100 900 300]);
tanSo = (-p.Nfft/2 : p.Nfft/2-1) * p.scs / 1e6;
stem(tanSo, fftshift(loai == 1), 'Marker', 'none', 'Color', [0.2 0.45 0.8]);
hold on; stem(0, 1, 'r', 'Marker', 'none', 'LineWidth', 2);
ylim([0 1.3]); yticks([]); grid on;
xlabel('Tần số so với tâm (MHz)');
title('Sau fftshift: 288 sóng mang con nằm từ -2.16 đến +2.16 MHz, đỏ = DC để trống');
exportgraphics(f, fullfile(ra, 'h4_pho-sau-fftshift.png'), 'Resolution', 150);

%% H5 - Lưới tài nguyên 288 x 14
% Vì sao vẽ: cho thấy dữ liệu được xếp theo tần số (dọc) x thời gian (ngang), điền theo cột.
p = nrParams();
bits = randi([0 1], p.nSC*p.nSym*2, 1);
luoi = taoLuoi(qamMod(bits, p), p);
f = figure('Theme', 'light', 'Position', [100 100 700 520]);
thuTu = reshape(1:p.nSC*p.nSym, p.nSC, p.nSym);   % số thứ tự ký hiệu trong vector đầu vào
imagesc(1:p.nSym, 1:p.nSC, thuTu); axis xy; colorbar;
xlabel('Symbol OFDM (thời gian) 1..14'); ylabel('Sóng mang con (tần số) 1..288');
title({'Lưới tài nguyên 288 x 14 = 4032 ô', 'Màu = thứ tự ký hiệu: điền hết cột 1 rồi mới sang cột 2'});
exportgraphics(f, fullfile(ra, 'h5_luoi-tai-nguyen.png'), 'Resolution', 150);

%% H6 - Một symbol OFDM trong miền thời gian, tô màu CP
% Vì sao vẽ: CP là bản sao đoạn cuối, dán lên đầu symbol.
x = ofdmMod(luoi, p);
cp = p.cpLen(1);
seg = real(x(1 : cp + p.Nfft));
f = figure('Theme', 'light', 'Position', [100 100 900 360]);
plot(1:numel(seg), seg, 'Color', [0.5 0.5 0.5]); hold on;
plot(1:cp, seg(1:cp), 'r', 'LineWidth', 1.6);
plot(numel(seg)-cp+1:numel(seg), seg(end-cp+1:end), 'r', 'LineWidth', 1.6);
xline(cp + 0.5, 'k--', 'hết CP');
grid on; xlim([1 numel(seg)]);
xlabel('Chỉ số mẫu'); ylabel('Phần thực');
title(sprintf('Symbol 1: CP (%d mẫu đỏ ở đầu) giống hệt %d mẫu cuối (đỏ ở cuối)', cp, cp));
exportgraphics(f, fullfile(ra, 'h6_cyclic-prefix.png'), 'Resolution', 150);

%% H7 - Cấu trúc 1 slot: 14 symbol, CP dài ở symbol 1 và 8
% Vì sao vẽ: giải thích p.cpLen và con số 7680 mẫu = 1 ms.
f = figure('Theme', 'light', 'Position', [100 100 1000 260]);
hold on; dau = 0;
for l = 1:p.nSym
    rectangle('Position', [dau 0 p.cpLen(l) 1], 'FaceColor', [0.85 0.2 0.2], 'EdgeColor', 'none');
    rectangle('Position', [dau+p.cpLen(l) 0 p.Nfft 1], 'FaceColor', [0.2 0.45 0.8], 'EdgeColor', 'w');
    text(dau + p.cpLen(l) + p.Nfft/2, 0.5, sprintf('%d', l), 'Color', 'w', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    dau = dau + p.cpLen(l) + p.Nfft;
end
xlim([0 dau]); ylim([0 1]); yticks([]);
xlabel(sprintf('Mẫu (tổng %d mẫu = %.1f ms ở %.2f MS/s)', dau, dau/p.fs*1e3, p.fs/1e6));
title('1 slot = 14 symbol. Đỏ = CP (40 mẫu ở symbol 1 và 8, 36 mẫu ở các symbol khác), xanh = 512 mẫu dữ liệu');
exportgraphics(f, fullfile(ra, 'h7_cau-truc-slot.png'), 'Resolution', 150);

fprintf('Đã lưu 7 hình minh hoạ vào %s\n', ra);

function t = tenDC(M)
% Tên điều chế để in lên hình.
if M == 4, t = 'QPSK'; else, t = sprintf('%dQAM', M); end
end
