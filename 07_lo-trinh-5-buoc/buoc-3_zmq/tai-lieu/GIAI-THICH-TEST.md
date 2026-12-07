# Giải thích 6 test mới của bước 3

Yêu cầu gốc: `04_kiem-thu/testplan_buoc3.md` (cuối file có mục "Thay đổi"). `runtests('04_kiem-thu')` chạy **81 test**: 75 của bước 1–2f, 6 của bước 3. Tất cả qua (07/12/2026).

| Mã | Test | Kiểm tra |
|---|---|---|
| Z1 | `test_zmq/testGoiIQ` | Gói fc32 đúng thứ tự [I Q I Q ...] float32, khứ hồi đúng |
| Z2 | `test_zmq/testCFOLienTuc` | CFO hai đoạn với `n0` = CFO cả đoạn |
| Z3 | `test_zmq/testChuaDu` | buf chưa đủ 2 khung: chờ, không cắt |
| Z4 | `test_zmq/testBatThuSau` | 5 lần, dòng 6 khung, CFO ngẫu nhiên, cắt đầu ngẫu nhiên, gói 4096: ≥ 4 slot, BER = 0 |
| Z5 | `test_zmq/testNhieu` | 20 khung, 12 dB, CFO 9 kHz: BER ≤ 2 × BER khi biết vị trí, không CFO |
| Z6 | `test_zmq/testZMQThat` | PUB/SUB thật qua 127.0.0.1: 20 gói nhận đủ, byte giống hệt |

## Hàm phụ trong `test_zmq.m`
- `taoDong(nKhung, k)`: dòng nKhung khung nối sát, payload `rng(1)` (giữ và trả lại trạng thái rng để không ảnh hưởng phần còn lại của test), qua kênh một lần.
- `giaiDong(dong, bits, p, goi)`: chia dòng thành gói, nối vào buf, gọi `layKhungTuDong` như `thu_zmq.m`, trả số bit lỗi mỗi slot. Chính là vòng thu nhưng không qua mạng, để test nhanh và lặp lại được.

## Từng test
- **Z1:** so 4 số đầu với `typecast` tự làm, để chắc thứ tự là I₁ Q₁ I₂ Q₂ (GNU Radio đọc được), không phải toàn I rồi toàn Q.
- **Z2:** cắt tín hiệu tại a = 3333 (không chia hết cho gì đặc biệt), gọi kênh hai lần với n0 = 0 và n0 = a, ghép lại phải bằng gọi một lần.
- **Z3:** buf dài 2·8228 − 1: thiếu đúng 1 mẫu thì chưa được cắt, `conLai` nguyên vẹn.
- **Z4:** 6 khung trừ tối đa 1 khung bị cắt đầu ⇒ còn ≥ 5 khung; khung đầu có thể bị cắt dở, và 1 khung cuối không đủ cửa sổ, nên đòi ≥ 4. **Lịch sử:** bản code đầu chỉ được 3 slot vì cửa sổ 2 khung chọn nhầm preamble sau (testplan, "Thay đổi").
- **Z5:** 12 dB (SNR thật 6 dB) để đủ lỗi bit mà so. Ngưỡng 2 lần cho phần CFO dư và đồng bộ.
- **Z6:** `pause(0.5)` trước khi gửi: PUB/SUB bỏ mọi gói gửi trước khi SUB kết nối xong ("slow joiner" của ZMQ); đây cũng là cơ chế làm máy thu bật sau chỉ nhận từ lúc bật. `RCVTIMEO` 2 s để test không treo. Cổng 5599 (khác 5555 của chương trình) để chạy test lúc máy phát đang chạy không bị đụng cổng.

---

## Thí nghiệm cài lỗi

Cài 8 lỗi vào bản sao code, mỗi lần một lỗi, chạy `test_zmq`. Chạy thật 07/12/2026.

| # | Lỗi cài vào | File | Test fail |
|---|---|---|---|
| L1 | Đảo I và Q khi đóng gói | `goiIQ.m` | Z1 |
| L2 | float64 thay float32 (16 byte/mẫu) | `goiIQ.m` | Z1 |
| L3 | Mở gói kiểu "toàn I rồi toàn Q" | `moGoiIQ.m` | Z1 |
| L4 | Bỏ `n0` (CFO mỗi đoạn từ pha 0) | `kenhTruyen.m` | Z2 |
| L5 | Cửa sổ đồng bộ dài 2 khung | `layKhungTuDong.m` | Z4 |
| L6 | Bỏ thừa 1 mẫu sau slot | `layKhungTuDong.m` | Z4 |
| L7 | Không bù CFO trước khi cắt slot | `layKhungTuDong.m` | Z4, Z5 |
| L8 | Chỉ đợi buf đủ 1 khung | `layKhungTuDong.m` | Z3, Z4, Z5 |

### Rút ra gì
- **8/8 lỗi bị bắt.**
- **L1–L3 chỉ Z1 bắt:** các test khác dùng `goiIQ` và `moGoiIQ` theo cặp, lỗi đối xứng tự khử nhau. Nhưng GNU Radio ở bước 4 chỉ dùng **một** phía, nên định dạng phải đúng tuyệt đối, đó là lý do Z1 so với `typecast` tự làm chứ không chỉ khứ hồi.
- **L6 (bỏ thừa 1 mẫu) bị Z4 bắt, không cần nhiễu.** Cơ chế khả dĩ (chưa kiểm riêng): buf mới bắt đầu ở mẫu thứ 2 của preamble kế tiếp, nên cửa sổ nKhung + 547 lúc đó chứa trọn phần [z; z] của hai preamble, và đồng bộ có thể chọn cái sau, bỏ mất một khung. Cửa sổ chỉ đúng khi buf luôn bắt đầu ngay sau một slot.
- **L7 chỉ lộ khi có CFO:** Z4 có CFO ngẫu nhiên ±14 kHz nên bắt được; nếu Z4 dùng CFO = 0 thì lỗi này lọt.
