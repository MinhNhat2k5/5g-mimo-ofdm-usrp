#!/usr/bin/env python3
# phat_thu_loopback.py  Bước 4: phát tx.dat lặp liên tục qua N210 (TX/RX) và đồng thời ghi rx.dat từ RX2.
# Thay cho flowgraph GRC để chạy lại bằng một lệnh, chỉ đổi gain trên dòng lệnh.
#   python 03_phan-cung-usrp/phat_thu_loopback.py --fc 2.45e9 --tx-gain 10 --rx-gain 20
#   python 03_phan-cung-usrp/phat_thu_loopback.py --gia        (bo giả, không cần phần cứng)
# An toàn: TX/RX -> suy hao 30 dB -> RX2. Không bao giờ nối thẳng.
import argparse, os, sys, time

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
THU_MUC = os.path.join(GOC, '05_du-lieu', 'iq-tho')
FS = 100e6 / 13   # N210 chỉ chạy 100 MHz/N; mẫu tx.dat giữ nguyên, không resample (HANDOFF mục 4)


def doc_tham_so():
    ap = argparse.ArgumentParser(description='Loopback N210: phát tx.dat, ghi rx.dat (fc32).')
    ap.add_argument('--fc', type=float, default=2.45e9, help='tần số trung tâm, phải nằm trong dải daughterboard')
    ap.add_argument('--tx-gain', type=float, default=10)
    ap.add_argument('--rx-gain', type=float, default=20)
    ap.add_argument('--nsamp', type=int, default=2_000_000, help='số mẫu ghi (2e6 ~ 0.26 s)')
    ap.add_argument('--addr', default='192.168.10.2')
    ap.add_argument('--tx', default=os.path.join(THU_MUC, 'tx.dat'))
    ap.add_argument('--rx', default=os.path.join(THU_MUC, 'rx.dat'))
    ap.add_argument('--gia', action='store_true', help='bo giả: suy hao + nhiễu trong GNU Radio thay cho N210')
    ap.add_argument('--in-thong-so', action='store_true', help='chỉ in thông số rồi thoát')
    return ap.parse_args()


def tao_flowgraph(a):
    from gnuradio import gr, blocks, analog
    tb = gr.top_block()
    nguon = blocks.file_source(gr.sizeof_gr_complex, a.tx, True)    # Repeat = Yes
    head = blocks.head(gr.sizeof_gr_complex, a.nsamp)
    ghi = blocks.file_sink(gr.sizeof_gr_complex, a.rx, False)
    ghi.set_unbuffered(False)
    if a.gia:
        # Bo giả: hệ số 0.05 (cỡ suy hao loopback), nhiễu nền ~ 26 dB dưới tín hiệu. Throttle giữ nhịp
        # vì không có bo nào giữ nhịp mẫu.
        tiet = blocks.throttle(gr.sizeof_gr_complex, FS)
        suy = blocks.multiply_const_cc(0.05)
        on = analog.noise_source_c(analog.GR_GAUSSIAN, 2e-4, 1)
        cong = blocks.add_cc()
        tb.connect(nguon, tiet, suy, (cong, 0))
        tb.connect(on, (cong, 1))
        tb.connect(cong, head, ghi)
    else:
        from gnuradio import uhd
        sink = uhd.usrp_sink(f'addr={a.addr}', uhd.stream_args(cpu_format='fc32', channels=[0]))
        src = uhd.usrp_source(f'addr={a.addr}', uhd.stream_args(cpu_format='fc32', channels=[0]))
        for khoi, ant, gain in ((sink, 'TX/RX', a.tx_gain), (src, 'RX2', a.rx_gain)):
            khoi.set_samp_rate(FS)
            khoi.set_center_freq(a.fc, 0)
            khoi.set_gain(gain, 0)
            khoi.set_antenna(ant, 0)
        print(f'Tốc độ mẫu thật: TX {sink.get_samp_rate():.2f}, RX {src.get_samp_rate():.2f} S/s')
        tb.connect(nguon, sink)
        tb.connect(src, head, ghi)
    return tb, head


def main():
    a = doc_tham_so()
    if a.in_thong_so:
        print(f'samp_rate={FS:.2f} fc={a.fc:.0f} tx_gain={a.tx_gain} rx_gain={a.rx_gain} '
              f'nsamp={a.nsamp} addr={a.addr} tx_ant=TX/RX rx_ant=RX2 tx={a.tx} rx={a.rx}')
        return
    if not os.path.isfile(a.tx):
        sys.exit(f'Không có file phát tx: {a.tx}')

    tb, head = tao_flowgraph(a)
    tb.start()
    # File Source lặp vô hạn nên flowgraph không tự dừng: chờ Head ghi đủ nsamp mẫu rồi dừng hẳn.
    han = time.time() + a.nsamp / FS * 5 + 10
    while head.nitems_written(0) < a.nsamp and time.time() < han:
        time.sleep(0.05)
    tb.stop()
    tb.wait()
    n = os.path.getsize(a.rx) // 8
    print(f'Đã ghi {a.rx}: {n} mẫu ({n / FS * 1e3:.1f} ms). Kiểm tiếp: python 03_phan-cung-usrp/kiem_rx.py')
    if n < a.nsamp:
        sys.exit('Ghi thiếu mẫu: xem terminal có chữ O/U/D (mất mẫu) không.')


if __name__ == '__main__':
    main()
