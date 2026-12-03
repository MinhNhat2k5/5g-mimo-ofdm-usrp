% startup.m - chạy tự động khi MATLAB mở trong thư mục Project/.
% Vì sao: hàm nằm rải ở sim/ và usrp/, thêm path một lần để gọi ở đâu cũng được.
root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, 'sim')));
addpath(genpath(fullfile(root, 'usrp')));
addpath(fullfile(root, 'tests'));
fprintf('Project path da nap: %s\n', root);
