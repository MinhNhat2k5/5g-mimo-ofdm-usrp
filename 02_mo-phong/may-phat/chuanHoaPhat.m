function tx = chuanHoaPhat(tx, p)
% chuanHoaPhat  Co khung phát về trong tầm DAC ±1 bằng hệ số cố định p.gPhat (bước 2e).
%   tx = chuanHoaPhat(tx, p)
% Vì sao hệ số cố định, không chia theo đỉnh từng khung: để công suất phát giống nhau mọi
% khung (bo thật đặt gain một lần), nên SNR ở máy thu có nghĩa ổn định.
% Cái giá: tín hiệu nhỏ đi g lần, SNR giảm 20*log10(g) dB (≈ 6.0 dB với g = 0.5).
% Máy thu không cần nhân lại 1/g: ước lượng kênh LS coi g là một phần của H.
tx = p.gPhat * tx;
end
