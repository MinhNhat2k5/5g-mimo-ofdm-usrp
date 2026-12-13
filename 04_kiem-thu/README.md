# 04 – Kiểm thử

Viết test **trước** khi viết code, từ yêu cầu chứ không từ code đã có.

| Loại | Chạy | Máy |
|---|---|---|
| MATLAB (`test_*.m`) | `startup`, rồi `runtests('04_kiem-thu')` | Windows |
| Python (`test_*.py`) | `python -m unittest 04_kiem-thu/test_phat_thu_mimo.py 04_kiem-thu/test_kiem_rx.py` | Mọi máy; test cần GNU Radio tự bỏ qua nếu thiếu |
| Python, script cũ | `python -m unittest 04_kiem-thu/test_phat_thu_loopback.py` | Chỉ Ubuntu |

Mỗi nhóm test có một testplan (`testplan_*.md`). Mọi lần đổi yêu cầu hoặc đổi test đều ghi vào mục "Thay đổi" của testplan đó.
