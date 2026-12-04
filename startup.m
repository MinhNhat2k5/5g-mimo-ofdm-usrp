% startup.m - MATLAB tự chạy file này khi mở MATLAB tại thư mục gốc project.
% Vì sao: code nằm ở nhiều thư mục con; thêm path một lần thì gọi hàm ở đâu cũng được.
root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, '02_mo-phong')));
addpath(genpath(fullfile(root, '03_phan-cung-usrp')));
addpath(fullfile(root, '04_kiem-thu'));
fprintf('Project path da nap: %s\n', root);
