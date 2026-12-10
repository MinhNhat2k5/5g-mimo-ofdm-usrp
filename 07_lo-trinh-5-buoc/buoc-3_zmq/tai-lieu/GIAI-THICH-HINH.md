# Giải thích hình bước 3

## `06_ket-qua/hinh/buoc3_chom-sao-zmq.png`: chòm sao slot cuối nhận qua ZMQ

Vẽ bởi `thu_zmq.m` sau khi nhận đủ 30 slot (chạy thật 07/12/2026: máy phát SNR 20 dB, CFO 9 kHz; máy thu bật trễ 20 s). Mỗi chấm là một ô dữ liệu QPSK của slot cuối, sau ZF và bù pha.

![Chòm sao slot cuối nhận qua ZMQ](../../../06_ket-qua/hinh/buoc3_chom-sao-zmq.png)

- **4 cụm rõ, nằm đúng ở (±0.71, ±0.71)**: dòng mẫu qua ZMQ không bị đứt hay sai thứ tự byte (nếu đảo I/Q, chòm sao bị lật qua đường chéo; nếu mất mẫu giữa slot, các cụm nhoè thành vòng).
- **Không xoay:** CFO 9 kHz đã được `dongBoCFO` + `buPhaCPE` bù; nếu CFO không liên tục giữa gói (bỏ `k.n0`) thì các cụm xoè thành vòng tròn (bài tự thử 2: BER 0.38).
- **Độ toả của cụm** do nhiễu: SNR thật 14 dB (20 dB − 6 dB do co g = 0.5). Số bit lỗi của slot cuối ghi ở tiêu đề hình (vài bit do nhiễu); BER cả 30 slot cỡ 4×10⁻⁵ (hai lần chạy thật: 3.6×10⁻⁵ và 4.9×10⁻⁵). Hình được vẽ lại mỗi lần chạy `thu_zmq.m`.
- Một vài điểm xa cụm là nhiễu lớn ngẫu nhiên, không phải lỗi hệ thống.
