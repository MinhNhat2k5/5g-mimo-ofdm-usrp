# test_phat_thu_loopback.py  Test cho 03_phan-cung-usrp/phat_thu_loopback.py, chạy ở chế độ --gia
# (bo giả trong GNU Radio: suy hao + nhiễu thay cho N210) nên không cần phần cứng.
# Chạy:  python -m unittest 04_kiem-thu/test_phat_thu_loopback.py   (python của radioconda)
import os, subprocess, sys, tempfile, unittest
import numpy as np

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT = os.path.join(GOC, '03_phan-cung-usrp', 'phat_thu_loopback.py')
sys.path.insert(0, os.path.join(GOC, '03_phan-cung-usrp'))
import kiem_rx  # noqa: E402

TX = os.path.join(GOC, '05_du-lieu', 'iq-tho', 'tx.dat')


def chay(*args):
    return subprocess.run([sys.executable, SCRIPT, *args], capture_output=True, text=True, timeout=120)


class TestPhatThuLoopback(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.rx = os.path.join(self.tmp, 'rx.dat')

    def test_P1_ghi_dung_so_mau(self):
        # Ghi đúng nsamp mẫu fc32 rồi tự dừng (File Source lặp vô hạn không được làm treo).
        r = chay('--gia', '--nsamp', '500000', '--rx', self.rx)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(os.path.getsize(self.rx), 8 * 500000)

    def test_P2_noi_dung_giai_duoc(self):
        # Bản ghi bo giả phải chứa khung lặp của tx.dat: kiem_rx tìm thấy khung, kết luận "tot".
        r = chay('--gia', '--nsamp', '600000', '--rx', self.rx)
        self.assertEqual(r.returncode, 0, r.stderr)
        kq = kiem_rx.phan_tich(kiem_rx.doc_file(self.rx), np.fromfile(TX, dtype=np.complex64))
        self.assertGreaterEqual(kq['so_khung'], 40)
        self.assertEqual(kq['ket_luan'], 'tot')

    def test_P3_thong_so_mac_dinh(self):
        # Mặc định phải đúng thông số đã chốt: 100e6/13, TX/RX -> RX2, IP 192.168.10.2.
        r = chay('--in-thong-so')
        self.assertEqual(r.returncode, 0, r.stderr)
        for chuoi in ('samp_rate=7692307.69', 'tx_ant=TX/RX', 'rx_ant=RX2', 'addr=192.168.10.2'):
            self.assertIn(chuoi, r.stdout)

    def test_P4_thieu_file_tx(self):
        # Không có tx.dat: báo lỗi rõ ràng, không treo, không tạo file thu.
        r = chay('--gia', '--tx', os.path.join(self.tmp, 'khong_co.dat'), '--rx', self.rx)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('tx', r.stderr.lower())
        self.assertFalse(os.path.exists(self.rx))


if __name__ == '__main__':
    unittest.main()
