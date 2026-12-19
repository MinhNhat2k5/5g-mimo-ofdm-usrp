#!/usr/bin/env python3
# phat_thu_mimo.py  Bước 4e: phát và thu đồng bộ trên hai bo N210 card Basic TX/RX, nối nhau bằng cáp MIMO.
#   MIMO hai bo:   python 03_phan-cung-usrp/phat_thu_mimo.py
#   SISO một bo:   python 03_phan-cung-usrp/phat_thu_mimo.py --addr 192.168.10.2 --tx tx.dat --rx rx.dat
#   Không cần bo:  python 03_phan-cung-usrp/phat_thu_mimo.py --gia
# An toàn: nối cáp RF1 -> RF2 phải qua suy hao. Bắt đầu với --bien-do nhỏ rồi mới tăng.
import argparse, os, sys, time
import numpy as np

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
THU_MUC = os.path.join(GOC, '05_du-lieu', 'iq-tho')
FS = 100e6 / 12      # hệ số chia chẵn: bo dùng được bộ lọc nửa băng, mép băng ít bị tụt hơn 100e6/13


def duong_dan(ten):
    # Chỉ ghi tên file thì hiểu là file trong 05_du-lieu/iq-tho.
    return ten if os.path.dirname(ten) else os.path.join(THU_MUC, ten)


def doc_tham_so():
    ap = argparse.ArgumentParser(description='Phát/thu đồng bộ N210 (card Basic), file fc32.')
    ap.add_argument('--addr', nargs='+', default=['192.168.10.2', '192.168.10.3'], help='IP, bo chủ đứng trước')
    ap.add_argument('--tx', nargs='+', default=['tx0.dat', 'tx1.dat'], help='mỗi bo một file phát')
    ap.add_argument('--rx', nargs='+', default=['rx0.dat', 'rx1.dat'], help='mỗi bo một file thu')
    ap.add_argument('--tx-fc', type=float, default=144e6)
    ap.add_argument('--rx-fc', type=float, default=44e6, help='ADC 100 MS/s gập 144 MHz về 44 MHz')
    ap.add_argument('--tx-subdev', default='A:A', help='giả định, sửa theo kết quả bước A1')
    ap.add_argument('--rx-subdev', default='A:A', help='giả định, sửa theo kết quả bước A1')
    ap.add_argument('--bien-do', type=float, default=0.1, help='nhân vào mẫu phát, trong khoảng (0; 1]')
    ap.add_argument('--nsamp', type=int, default=1_000_000, help='số mẫu ghi mỗi bo (1e6 ~ 0.12 s)')
    ap.add_argument('--bo-lang', type=int, default=76923, help='số mẫu lặng đầu file phát bị bỏ qua')
    ap.add_argument('--gia', action='store_true', help='bo giả: kênh + nhiễu trong GNU Radio')
    a = ap.parse_args()
    a.tx, a.rx = [duong_dan(t) for t in a.tx], [duong_dan(t) for t in a.rx]
    return a


def kiem_truoc(a):
    # Bắt mọi lỗi tham số ở đây, trước khi mở bo, để không phát nhầm rồi mới báo lỗi.
    if not len(a.addr) == len(a.tx) == len(a.rx):
        sys.exit(f'Số bo ({len(a.addr)}), file phát ({len(a.tx)}), file thu ({len(a.rx)}) phải bằng nhau.')
    if not 0 < a.bien_do <= 1:
        sys.exit('--bien-do phải trong khoảng (0; 1].')
    for t in a.tx:
        if not os.path.isfile(t):
            sys.exit(f'Không có file phát: {t}')
    mau = [np.fromfile(t, np.complex64) for t in a.tx]
    if len({len(x) for x in mau}) > 1:
        # Dài khác nhau thì sau một vòng lặp hai bo phát lệch khung nhau.
        sys.exit(f'Các file phát dài khác nhau: {[len(x) for x in mau]} mẫu.')
    if len(mau[0]) <= a.bo_lang:
        sys.exit(f'File phát chỉ có {len(mau[0])} mẫu, không còn gì sau khi bỏ {a.bo_lang} mẫu lặng.')
    # np.max chứ không phải max của Python: max bỏ qua NaN khi nó không đứng đầu danh sách.
    dinh = a.bien_do * np.max([np.abs(x.view(np.float32)).max() for x in mau])
    if np.isnan(dinh):
        sys.exit('File phát hỏng: có mẫu không phải là số (NaN). Chép hoặc tạo lại file.')
    if dinh > 1:
        sys.exit(f'Đỉnh I/Q sau khi nhân là {dinh:.2f} > 1: DAC sẽ cắt. Giảm --bien-do.')
    print(f'Đỉnh I/Q phát ra: {dinh:.3f} (DAC tối đa 1)')


def dong_bo(sink, source):
    # Bo 2 (mboard 1) lấy nhịp và thời gian của bo 1 qua cáp MIMO. Không có nhịp chung thì hai bo
    # lệch tần số nhau, máy thu không tách được hai luồng.
    for khoi in (sink, source):
        khoi.set_clock_source('mimo', 1)
        khoi.set_time_source('mimo', 1)
    for _ in range(20):      # tối đa 2 s
        if source.get_mboard_sensor('mimo_locked', 1).to_bool():
            break
        time.sleep(0.1)
    else:
        sys.exit('Bo 2 không khoá nhịp (mimo_locked sai): kiểm cáp MIMO. Không phát.')
    # Chỉ đặt giờ bo 1; bo 2 tự nhận giờ qua cáp.
    from gnuradio import uhd
    source.set_time_now(uhd.time_spec(0.0), 0)
    time.sleep(0.1)
    lech = abs(source.get_time_now(1).get_real_secs() - source.get_time_now(0).get_real_secs())
    if lech > 0.01:          # kiểm thô: hai lần đọc qua mạng cách nhau cỡ ms
        sys.exit(f'Giờ hai bo lệch {lech:.3f} s: kiểm cáp MIMO. Không phát.')


def tao_bo_that(a):
    from gnuradio import uhd
    n = len(a.addr)
    dia_chi = f'addr={a.addr[0]}' if n == 1 else ','.join(f'addr{i}={ip}' for i, ip in enumerate(a.addr))
    kenh = list(range(n))    # mỗi bo một kênh: kênh i = bo i
    sink = uhd.usrp_sink(dia_chi, uhd.stream_args(cpu_format='fc32', channels=kenh))
    source = uhd.usrp_source(dia_chi, uhd.stream_args(cpu_format='fc32', channels=kenh))
    for khoi, fc, subdev in ((sink, a.tx_fc, a.tx_subdev), (source, a.rx_fc, a.rx_subdev)):
        for i in kenh:
            khoi.set_subdev_spec(subdev, i)
        khoi.set_samp_rate(FS)
        for i in kenh:       # card Basic không có tên anten và gain nên không đặt
            khoi.set_center_freq(fc, i)
    if n > 1:
        dong_bo(sink, source)
    for ten, khoi in (('TX', sink), ('RX', source)):
        fs = khoi.get_samp_rate()
        print(f'{ten}: {fs:.2f} S/s, ' + ', '.join(f'bo {i + 1} {khoi.get_center_freq(i) / 1e6:.3f} MHz' for i in kenh))
        if abs(fs - FS) > 1:
            print(f'CẢNH BÁO: {ten} không chạy đúng {FS:.2f} S/s.')
    # Hẹn giờ: mọi kênh phát bắt đầu cùng lúc, mọi kênh thu bắt đầu cùng lúc, nên hai file thu
    # thẳng hàng theo mẫu. Thu trễ 0.1 s để bỏ đoạn bo phát mới khởi động.
    t0 = source.get_time_now(0).get_real_secs() + 1.0
    sink.set_start_time(uhd.time_spec(t0))
    source.set_start_time(uhd.time_spec(t0 + 0.1))
    return sink, source


def noi_bo_gia(tb, vao):
    # Thay hai bo bằng y = H x + nhiễu. Throttle giữ nhịp vì không có bo nào giữ nhịp mẫu.
    from gnuradio import analog, blocks, gr
    n = len(vao)
    H = [[0.5, 0.25], [0.2, 0.5]] if n == 2 else [[0.5 * (i == j) for j in range(n)] for i in range(n)]
    ra = []
    nhip = [blocks.throttle(gr.sizeof_gr_complex, FS) for _ in range(n)]
    for i in range(n):
        tb.connect(vao[i], nhip[i])
    for r in range(n):
        cong = blocks.add_cc()
        for t in range(n):
            he_so = blocks.multiply_const_cc(H[r][t])
            tb.connect(nhip[t], he_so, (cong, t))
        tb.connect(analog.noise_source_c(analog.GR_GAUSSIAN, 1e-4, r + 1), (cong, n))
        ra.append(cong)
    return ra


def tao_flowgraph(a):
    from gnuradio import blocks, gr
    tb = gr.top_block()
    c = gr.sizeof_gr_complex
    phat = []
    for t in a.tx:
        # Lặp từ sau đoạn lặng. Lặp cả đoạn lặng thì giữa bản ghi có khoảng chỉ có nhiễu,
        # giaiDong sẽ giải ra slot rác ở đó.
        nguon = blocks.file_source(c, t, True, a.bo_lang, 0)
        nhan = blocks.multiply_const_cc(a.bien_do)
        tb.connect(nguon, nhan)
        phat.append(nhan)
    if a.gia:
        thu = noi_bo_gia(tb, phat)
    else:
        sink, source = tao_bo_that(a)
        for i, khoi in enumerate(phat):
            tb.connect(khoi, (sink, i))
        thu = [(source, i) for i in range(len(a.rx))]
    heads = []
    for dau, t in zip(thu, a.rx):
        head = blocks.head(c, a.nsamp)
        tb.connect(dau, head, blocks.file_sink(c, t, False))
        heads.append(head)
    return tb, heads


def main():
    a = doc_tham_so()
    kiem_truoc(a)
    tb, heads = tao_flowgraph(a)
    tb.start()
    # Bên phát lặp vô hạn nên flowgraph không tự dừng: chờ mọi file đủ mẫu, hoặc quá giờ.
    han = time.time() + a.nsamp / FS * 5 + 10
    while min(h.nitems_written(0) for h in heads) < a.nsamp and time.time() < han:
        time.sleep(0.05)
    tb.stop()
    tb.wait()
    so_mau = [os.path.getsize(t) // 8 for t in a.rx]
    for t, n in zip(a.rx, so_mau):
        print(f'Đã ghi {t}: {n} mẫu ({n / FS * 1e3:.1f} ms)')
    if min(so_mau) < a.nsamp:
        sys.exit('Ghi thiếu mẫu: xem terminal có chữ O/U/D/L (mất mẫu, trễ giờ) không.')
    print('Thấy O, U, D hoặc L ở trên thì ghi lại. Nếu không: chép file sang Windows, chạy '
          + ('thu_mimo.m' if len(a.rx) > 1 else 'thu_file.m'))


if __name__ == '__main__':
    main()
