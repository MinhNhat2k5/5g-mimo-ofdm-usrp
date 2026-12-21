# B1 – Chạy toàn bộ test MATLAB sau đợt dọn main (21/12/2026)

## Mục đích

Kiểm đợt dọn `main` ngày 21/12/2026 (xoá `test_pipeline_5g_toolbox.m` và chuỗi 5G Toolbox cũ, gộp nhánh Hưng, Thành) không làm hỏng test nào. Trước đợt dọn chưa ai chạy lại.

## Lệnh

Claude chạy trên Windows, MATLAB R2025a, nhánh `main` commit `8c719b5`, ở thư mục `Project`:

```matlab
startup; r = runtests('04_kiem-thu'); disp(table(r));
fprintf('TONG: %d test, %d pass, %d fail, %d incomplete\n', numel(r), nnz([r.Passed]), nnz([r.Failed]), nnz([r.Incomplete]));
```

Output thô: `B1_runtests-matlab.log`. Các cảnh báo `C:\cvx\...` ở đầu log là đường dẫn CVX trong cấu hình MATLAB của máy, không liên quan project.

## Kết quả

| Mục | Giá trị |
|---|---|
| Số bộ test | 25 |
| Số test | **156** (HANDOFF-MIMO ghi 126; phần tăng chủ yếu từ `test_nang_cap_may_phat`, `test_nang_cap_may_thu` của Hưng, Thành) |
| Passed | **156** |
| Failed | 0 |
| Incomplete | 0 |
| `git status` trước và sau | Giống nhau: test không ghi đè file nào trong repo |

## Kết luận

**Đạt.** Đợt dọn main không làm hỏng test nào.
