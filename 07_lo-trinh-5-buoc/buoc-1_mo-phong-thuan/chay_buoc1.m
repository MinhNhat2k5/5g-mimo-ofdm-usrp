% chay_buoc1.m  Bước 1 - mô phỏng thuần: máy phát nối thẳng máy thu, không nhiễu.
% Mục tiêu: BER = 0, chứng minh máy phát và máy thu là cặp ngược đúng.
% Chạy: mở file này trong MATLAB, bấm Run (hoặc gõ chay_buoc1).

clear; close all;

% --- Nạp path cho toàn project (vì sao: hàm nằm ở 02_mo-phong/) ---
goc = fileparts(fileparts(fileparts(mfilename('fullpath'))));   % lùi 2 cấp về thư mục gốc
run(fullfile(goc, 'startup.m'));
thuMucHinh = fullfile(goc, '06_ket-qua', 'hinh');

rng(1);                                    % cố định số ngẫu nhiên để lần chạy nào cũng giống nhau

for M = [4 16]
    p = nrParams('modOrder', M);
    tenDieuChe = sprintf('%dQAM', M);
    if M == 4, tenDieuChe = 'QPSK'; end

    % ===== Máy phát =====
    nBit = p.nSC * p.nSym * log2(M);       % số bit vừa đủ 1 slot
    bits = randi([0 1], nBit, 1);
    symTx = qamMod(bits, p);
    gridTx = taoLuoi(symTx, p);
    tx = ofdmMod(gridTx, p);

    % ===== Kênh truyền: lý tưởng =====
    rx = tx;                               % bước 2 sẽ thay dòng này bằng hàm kênh

    % ===== Máy thu =====
    gridRx = ofdmDemod(rx, p);
    symRx = layLuoi(gridRx, p);
    bitsRx = qamDemod(symRx, p);

    % ===== Kết quả =====
    nLoi = sum(bitsRx ~= bits);
    fprintf('%-6s: %d bit, %d bit sai, BER = %g\n', tenDieuChe, nBit, nLoi, nLoi/nBit);

    % Chòm sao: điểm thu phải trùng khít điểm phát.
    % Theme light: hình nền trắng để in vào báo cáo, không phụ thuộc giao diện MATLAB của máy.
    f1 = figure('Name', ['Chom sao ' tenDieuChe], 'Theme', 'light');
    plot(real(symRx), imag(symRx), '.', 'MarkerSize', 14);
    axis equal; grid on;
    xlim([-1.3 1.3]); ylim([-1.3 1.3]);    % chừa lề: điểm ngoài cùng ở ±0.95, không bị mép khung cắt
    xlabel('I'); ylabel('Q');
    title(sprintf('Chòm sao %s thu được - bước 1 (BER = %g)', tenDieuChe, nLoi/nBit));
    exportgraphics(f1, fullfile(thuMucHinh, sprintf('buoc1_chom-sao_%s.png', lower(tenDieuChe))));
end

% Phổ 1 slot: thấy dải 288 sóng mang con (~4.3 MHz), lỗ ở DC, hai bên là dải bảo vệ.
N = numel(tx);                             % 7680 mẫu, chẵn
X = fftshift(fft(tx));
f = (-N/2 : N/2-1).' * p.fs / N;           % trục tần số sau fftshift
f2 = figure('Name', 'Pho tin hieu', 'Theme', 'light');
plot(f/1e6, 20*log10(abs(X) + eps));
grid on; xlabel('Tần số (MHz)'); ylabel('Biên độ (dB)');
title('Phổ tín hiệu OFDM 1 slot - bước 1');
exportgraphics(f2, fullfile(thuMucHinh, 'buoc1_pho.png'));

fprintf('Hình đã lưu ở %s\n', thuMucHinh);
