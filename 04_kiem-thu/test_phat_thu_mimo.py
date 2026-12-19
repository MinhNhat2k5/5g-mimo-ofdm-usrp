# test_phat_thu_mimo.py  Test cho 03_phan-cung-usrp/phat_thu_mimo.py (testplan_buoc4e).
#   Nhóm W: thay gnuradio bằng bản giả chỉ ghi lại lệnh, chạy được trên mọi máy, không cần bo.
#   Nhóm U: cần GNU Radio thật (Ubuntu, python của radioconda), chế độ --gia, không cần bo.
# Chạy:  python -m unittest 04_kiem-thu/test_phat_thu_mimo.py
import contextlib, importlib.util, io, os, subprocess, sys, tempfile, unittest
from unittest import mock
import numpy as np

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT = os.path.join(GOC, '03_phan-cung-usrp', 'phat_thu_mimo.py')
IQ = os.path.join(GOC, '05_du-lieu', 'iq-tho')
CO_GNURADIO = importlib.util.find_spec('gnuradio') is not None
N_LANG, N_KHUNG = 76923, 8228


class BoGia:
    """Bản giả của gnuradio: mọi lệnh gọi lên khối UHD được ghi vào self.lenh theo thứ tự."""

    def __init__(self, khoa_mimo=True):
        self.lenh = []            # (tên khối, tên lệnh, tham số)
        self.noi = []             # tham số từng lần connect
        self.file_phat, self.file_thu = [], []
        self.da_chay = False
        self.khoa_mimo = khoa_mimo
        self.nsamp = 0
        uhd = mock.MagicMock()
        uhd.time_spec.side_effect = float                       # thời gian là số giây cho dễ so
        uhd.usrp_sink.side_effect = lambda *a, **k: self.khoi('sink', a, k)
        uhd.usrp_source.side_effect = lambda *a, **k: self.khoi('source', a, k)
        uhd.stream_args.side_effect = lambda **k: k
        blocks, gr, analog = mock.MagicMock(), mock.MagicMock(), mock.MagicMock()
        gr.sizeof_gr_complex = 8
        tb = gr.top_block.return_value
        tb.connect.side_effect = lambda *a: self.noi.append(a)
        tb.start.side_effect = self.chay
        blocks.file_source.side_effect = self.tao_file_phat
        blocks.file_sink.side_effect = self.tao_file_thu
        blocks.head.side_effect = self.tao_head
        # Mỗi lần gọi một khối riêng; mặc định MagicMock trả chung một khối, hai kênh sẽ nhập làm một.
        blocks.multiply_const_cc.side_effect = lambda k: mock.MagicMock(name='multiply_const')
        goc = mock.MagicMock(gr=gr, blocks=blocks, analog=analog, uhd=uhd)
        self.modules = {'gnuradio': goc, 'gnuradio.gr': gr, 'gnuradio.blocks': blocks,
                        'gnuradio.analog': analog, 'gnuradio.uhd': uhd}

    def khoi(self, ten, a, k):
        self.lenh.append((ten, 'tao', (a, k)))
        m = mock.MagicMock(name=ten)

        def ghi(lenh, tra_ve=None):
            def ham(*x, **y):
                self.lenh.append((ten, lenh, x + tuple(y.values())))
                return tra_ve(*x) if callable(tra_ve) else tra_ve
            return ham
        for lenh in ('set_clock_source', 'set_time_source', 'set_time_now', 'set_start_time',
                     'set_samp_rate', 'set_center_freq', 'set_subdev_spec', 'set_antenna',
                     'set_gain', 'set_normalized_gain'):
            getattr(m, lenh).side_effect = ghi(lenh)
        m.get_mboard_sensor.side_effect = ghi(
            'get_mboard_sensor', lambda *x: mock.MagicMock(to_bool=lambda: self.khoa_mimo))
        m.get_time_now.side_effect = lambda mb=0: mock.MagicMock(get_real_secs=lambda: 0.25)
        m.get_samp_rate.return_value = 100e6 / 12
        m.get_center_freq.return_value = 0.0
        setattr(self, ten, m)
        return m

    def tao_file_phat(self, *a, **k):
        m = mock.MagicMock(name='file_source')
        self.file_phat.append((m, a, k))
        return m

    def tao_file_thu(self, itemsize, ten, *a):
        m = mock.MagicMock(name='file_sink')
        self.file_thu.append((m, ten))
        return m

    def tao_head(self, itemsize, n):
        self.nsamp = n
        return mock.MagicMock(name='head', **{'nitems_written.return_value': n})

    def chay(self):
        self.da_chay = True
        for _, ten in self.file_thu:                            # bo giả ghi đủ mẫu ngay
            np.zeros(self.nsamp, np.complex64).tofile(ten)

    def goi(self, khoi, lenh):
        return [x for k, l, x in self.lenh if k == khoi and l == lenh]

    def den(self, dich):
        """Đi ngược dây nối, trả khối đầu nguồn của đầu vào (khối, cổng) hoặc khối."""
        for day in self.noi:
            for a, b in zip(day, day[1:]):
                if b is dich or (isinstance(b, tuple) and b == dich):
                    a0 = a[0] if isinstance(a, tuple) else a
                    tiep = self.den(a0)
                    return tiep if tiep is not None else a
        return None


class NhomW(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.tx = [self.tao_tx('a.dat'), self.tao_tx('b.dat')]
        self.rx = [os.path.join(self.tmp, f'r{i}.dat') for i in range(2)]

    def tao_tx(self, ten, n=N_LANG + 2 * N_KHUNG, dinh=0.8):
        x = np.zeros(n, np.complex64)
        x[N_LANG:] = dinh
        duong_dan = os.path.join(self.tmp, ten)
        x.tofile(duong_dan)
        return duong_dan

    def chay(self, *args, **bo):
        """Chạy main() với gnuradio giả. Trả (bo giả, mã thoát, chữ in ra)."""
        spec = importlib.util.spec_from_file_location('phat_thu_mimo', SCRIPT)
        mod = importlib.util.module_from_spec(spec)
        b, ra, ma = BoGia(**bo), io.StringIO(), 0
        with mock.patch.dict(sys.modules, b.modules), mock.patch.object(sys, 'argv', ['x', *args]), \
                mock.patch('time.sleep'), contextlib.redirect_stdout(ra), contextlib.redirect_stderr(ra):
            spec.loader.exec_module(mod)
            try:
                mod.main()
            except SystemExit as e:
                ma = 0 if e.code in (None, 0) else 1
                print(e.code, file=ra)          # Python chỉ in thông báo này khi script chạy độc lập
        return b, ma, ra.getvalue()

    def hai_bo(self, *them, **bo):
        return self.chay('--tx', *self.tx, '--rx', *self.rx, '--nsamp', '1000', *them, **bo)

    def test_W1_mac_dinh(self):
        b, ma, ra = self.hai_bo()
        self.assertEqual(ma, 0, ra)
        for k in ('sink', 'source'):
            (a, _), = b.goi(k, 'tao')
            self.assertIn('addr0=192.168.10.2', a[0])
            self.assertIn('addr1=192.168.10.3', a[0])
            self.assertEqual(list(a[1]['channels']), [0, 1])
            self.assertAlmostEqual(b.goi(k, 'set_samp_rate')[0][0], 100e6 / 12, places=2)
        he_so = [c.args[0] for c in b.modules['gnuradio.blocks'].multiply_const_cc.call_args_list]
        self.assertEqual(he_so, [0.1, 0.1])

    def test_W2_kiem_truoc(self):
        ngan = self.tao_tx('ngan.dat', N_LANG + N_KHUNG)
        to = self.tao_tx('to.dat', dinh=1.5)
        hong = self.tao_tx('hong.dat', dinh=np.nan)             # file hỏng: mẫu không phải là số
        rx = ['--rx', *self.rx]
        cac_loi = {
            'thiếu file': ['--tx', self.tx[0], os.path.join(self.tmp, 'khong.dat'), *rx],
            'số file tx': ['--tx', self.tx[0], *rx],
            'số file rx': ['--tx', *self.tx, '--rx', self.rx[0]],
            'lệch độ dài': ['--tx', self.tx[0], ngan, *rx],
            'biên độ 0': ['--tx', *self.tx, *rx, '--bien-do', '0'],
            'biên độ 1.5': ['--tx', *self.tx, *rx, '--bien-do', '1.5'],
            'vượt 1': ['--tx', self.tx[0], to, *rx, '--bien-do', '0.9'],
            'NaN ở file 1': ['--tx', hong, self.tx[1], *rx],
            'NaN ở file 2': ['--tx', self.tx[0], hong, *rx],
        }
        for ten, args in cac_loi.items():
            with self.subTest(ten):
                b, ma, _ = self.chay(*args)
                self.assertNotEqual(ma, 0)
                self.assertEqual(b.lenh, [])                    # chưa chạm vào bo
                self.assertFalse(b.da_chay)

    def test_W3_nguon_mimo(self):
        b, ma, ra = self.hai_bo()
        self.assertEqual(ma, 0, ra)
        for k in ('sink', 'source'):
            self.assertEqual(b.goi(k, 'set_clock_source'), [('mimo', 1)])
            self.assertEqual(b.goi(k, 'set_time_source'), [('mimo', 1)])

    def test_W4_khong_khoa(self):
        b, ma, ra = self.hai_bo(khoa_mimo=False)
        self.assertNotEqual(ma, 0)
        self.assertFalse(b.da_chay)
        self.assertIn('mimo', ra.lower())

    def test_W5_hen_gio(self):
        b, ma, ra = self.hai_bo()
        self.assertEqual(ma, 0, ra)
        (phat,), = b.goi('sink', 'set_start_time')
        (thu,), = b.goi('source', 'set_start_time')
        self.assertGreater(phat, 0.25)                          # sau giờ hiện tại của bo
        self.assertAlmostEqual(thu - phat, 0.1, places=9)
        ten = [l for _, l, _ in b.lenh]
        self.assertIn('set_time_now', ten)
        self.assertLess(ten.index('get_mboard_sensor'), ten.index('set_time_now'))   # khoá rồi mới đặt giờ
        self.assertLess(ten.index('set_time_now'), ten.index('set_start_time'))

    def test_W6_tan_so_subdev(self):
        b, ma, ra = self.hai_bo('--tx-subdev', 'A:B', '--rx-subdev', 'A:A')
        self.assertEqual(ma, 0, ra)
        self.assertEqual(b.goi('sink', 'set_center_freq'), [(144e6, 0), (144e6, 1)])
        self.assertEqual(b.goi('source', 'set_center_freq'), [(44e6, 0), (44e6, 1)])
        self.assertEqual(b.goi('sink', 'set_subdev_spec'), [('A:B', 0), ('A:B', 1)])
        self.assertEqual(b.goi('source', 'set_subdev_spec'), [('A:A', 0), ('A:A', 1)])
        for lenh in ('set_antenna', 'set_gain', 'set_normalized_gain'):
            self.assertEqual(b.goi('sink', lenh) + b.goi('source', lenh), [], lenh)

    def test_W7_bo_doan_lang(self):
        b, ma, ra = self.hai_bo()
        self.assertEqual(ma, 0, ra)
        for _, a, k in b.file_phat:
            day_du = dict(zip(('itemsize', 'filename', 'repeat', 'offset', 'len'), a), **k)
            self.assertTrue(day_du['repeat'])
            self.assertEqual(day_du['offset'], N_LANG)

    def test_W8_mot_bo(self):
        b, ma, ra = self.chay('--addr', '192.168.10.2', '--tx', self.tx[0], '--rx', self.rx[0],
                              '--nsamp', '1000')
        self.assertEqual(ma, 0, ra)
        for k in ('sink', 'source'):
            self.assertEqual(list(b.goi(k, 'tao')[0][0][1]['channels']), [0])
            self.assertEqual(len(b.goi(k, 'set_center_freq')), 1)
            for lenh in ('set_clock_source', 'set_time_source', 'get_mboard_sensor'):
                self.assertEqual(b.goi(k, lenh), [], lenh)

    def test_W9_khong_trao_bo(self):
        b, ma, ra = self.hai_bo()
        self.assertEqual(ma, 0, ra)
        for i in range(2):
            khoi_phat = {id(m): a[1] for m, a, _ in b.file_phat}
            self.assertEqual(khoi_phat[id(b.den((b.sink, i)))], self.tx[i])
            khoi_thu = {ten: m for m, ten in b.file_thu}
            self.assertEqual(b.den(khoi_thu[self.rx[i]]), (b.source, i))


@unittest.skipUnless(CO_GNURADIO, 'cần GNU Radio thật: chạy trên Ubuntu')
class NhomU(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.rx = [os.path.join(self.tmp, f'rx{i}.dat') for i in range(2)]

    def chay(self, *args):
        r = subprocess.run([sys.executable, SCRIPT, '--gia', '--nsamp', '300000', *args],
                           capture_output=True, text=True, timeout=120)
        self.assertEqual(r.returncode, 0, r.stderr)

    def test_U1_du_mau(self):
        self.chay('--rx', *self.rx)
        for ten in self.rx:
            self.assertEqual(os.path.getsize(ten), 8 * 300000)

    def test_U2_khung_noi_lien_thang_hang(self):
        self.chay('--rx', *self.rx)
        sys.path.insert(0, os.path.join(GOC, '03_phan-cung-usrp'))
        import kiem_rx
        ref = np.fromfile(os.path.join(IQ, 'tx0.dat'), np.complex64)[N_LANG:N_LANG + 548]
        vi_tri = [kiem_rx.tim_khung(np.fromfile(t, np.complex64).astype(complex),
                                    ref.astype(complex), 0.9)[0] for t in self.rx]
        self.assertGreaterEqual(len(vi_tri[0]), 35)
        np.testing.assert_array_equal(np.diff(vi_tri[0]), N_KHUNG)
        np.testing.assert_array_equal(vi_tri[0], vi_tri[1])

    def test_U3_mot_bo(self):
        self.chay('--addr', '192.168.10.2', '--tx', 'tx.dat', '--rx', self.rx[0])
        self.assertEqual(os.path.getsize(self.rx[0]), 8 * 300000)


if __name__ == '__main__':
    unittest.main()
