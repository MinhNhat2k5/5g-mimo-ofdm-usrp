% startup.m - MATLAB tự chạy file này khi mở MATLAB tại thư mục gốc project.
% Vì sao: code nằm ở nhiều thư mục con; thêm path một lần thì gọi hàm ở đâu cũng được.
root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, '02_mo-phong')));
addpath(genpath(fullfile(root, '03_phan-cung-usrp')));
addpath(fullfile(root, '04_kiem-thu'));
% Bước 3 (ZMQ): MATLAB cần CPython 3.9-3.12 có pyzmq. Trỏ tới bản cài riêng nếu có và chưa nạp
% Python nào (pyenv không đổi được sau khi đã nạp). OutOfProcess: lỗi Python không làm treo MATLAB.
pyExe = fullfile(getenv('LOCALAPPDATA'), 'Programs', 'Python311', 'python.exe');
if isfile(pyExe) && pyenv().Status == "NotLoaded"
    pyenv('Version', pyExe, 'ExecutionMode', 'OutOfProcess');
end
fprintf('Project path da nap: %s\n', root);
