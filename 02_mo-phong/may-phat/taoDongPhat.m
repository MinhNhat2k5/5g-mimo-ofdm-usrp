function [x, nCat] = taoDongPhat(khung, nLap, nLang)
% taoDongPhat  Dòng mẫu để ghi file phát cho bo (bước 4): [nLang mẫu 0; khung lặp nLap lần].
%   [x, nCat] = taoDongPhat(khung, nLap, nLang)   nCat: số giá trị I/Q đã bị cắt ở ±1
% Vì sao có đoạn lặng đầu: bo và GNU Radio cần vài ms để ổn định sau khi bắt đầu phát/thu.
% Vì sao lặp khung: máy thu bắt đầu ghi ở chỗ bất kỳ vẫn có nhiều khung trọn vẹn để giải.
x = [zeros(nLang, 1); repmat(khung(:), nLap, 1)];
% Cắt I, Q riêng ở ±1 như DAC (mô hình k.catDAC của 2e): g = 0.5 vẫn để lọt vài mẫu hiếm
% (khung seed 1: 2/16456 giá trị, đỉnh 1.093). Tự cắt ở đây để không gửi mẫu > 1 cho UHD,
% vì chưa chắc UHD xử lý mẫu vượt biên giống DAC.
nCat = sum(abs([real(x); imag(x)]) > 1);
x = complex(min(max(real(x), -1), 1), min(max(imag(x), -1), 1));
end
