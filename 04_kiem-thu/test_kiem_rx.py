# test_kiem_rx.py  Test cho 03_phan-cung-usrp/kiem_rx.py (kiểm nhanh rx.dat trên Ubuntu).
# Chạy:  python -m unittest 04_kiem-thu/test_kiem_rx.py   (ở gốc nhánh)
# Bản ghi giả lập từ tx.dat thật: nhân hệ số nhỏ (suy hao bo), trễ ngẫu nhiên, thêm nhiễu.
import os, sys, unittest
import numpy as np

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(GOC, '03_phan-cung-usrp'))
import kiem_rx  # noqa: E402

TX = np.fromfile(os.path.join(GOC, '05_du-lieu', 'iq-tho', 'tx.dat'), dtype=np.complex64)
rng = np.random.default_rng(1)


def nhieu(n, sigma):
    return (sigma / np.sqrt(2) * (rng.standard_normal(n) + 1j * rng.standard_normal(n))).astype(np.complex64)


def ban_ghi(he_so, snr_db, tre=12345, n=600_000):
    # Bo phát lặp tx.dat; bản ghi bắt đầu ở vị trí tuỳ ý (tre) trong dòng lặp.
    dong = np.tile(TX, int(np.ceil((n + tre) / len(TX))) + 1)[tre:tre + n] * he_so
    p_tin_hieu = np.mean(np.abs(TX[TX != 0]) ** 2) * he_so ** 2
    return (dong + nhieu(n, np.sqrt(p_tin_hieu / 10 ** (snr_db / 10)))).astype(np.complex64)


class TestKiemRx(unittest.TestCase):
    def test_R1_tim_du_khung(self):
        # 600k mẫu ~ 2.5 lần dòng phát (20 khung/lần): phải thấy >= 45 khung, khoảng cách 8228 mẫu.
        kq = kiem_rx.phan_tich(ban_ghi(0.05, 20), TX)
        self.assertGreaterEqual(kq['so_khung'], 45)
        # Giữa 2 khung liền: 8228 mẫu; qua chỗ lặp lại file: thêm 76 923 mẫu lặng.
        self.assertTrue(set(np.diff(kq['vi_tri'])) <= {8228, 8228 + 76923})
        self.assertEqual(kq['ket_luan'], 'tot')

    def test_R2_bao_hoa(self):
        # Gain quá cao: cắt ±1 như ADC -> báo bão hoà, khuyên giảm gain.
        x = ban_ghi(3.0, 30)
        x = (np.clip(x.real, -1, 1) + 1j * np.clip(x.imag, -1, 1)).astype(np.complex64)
        kq = kiem_rx.phan_tich(x, TX)
        self.assertGreater(kq['bao_hoa'], 1e-3)
        self.assertEqual(kq['ket_luan'], 'bao_hoa')

    def test_R3_chi_co_nhieu(self):
        # Bên phát không chạy: không có khung -> khuyên kiểm fc/cáp/tăng gain.
        kq = kiem_rx.phan_tich(nhieu(600_000, 1e-3), TX)
        self.assertEqual(kq['so_khung'], 0)
        self.assertEqual(kq['ket_luan'], 'khong_co_khung')

    def test_R4_tin_hieu_yeu(self):
        # Tín hiệu rất nhỏ (RMS < 0.001) nhưng vẫn tìm được khung -> khuyên tăng gain.
        kq = kiem_rx.phan_tich(ban_ghi(0.002, 15), TX)
        self.assertGreater(kq['so_khung'], 0)
        self.assertLess(kq['rms'], 1e-3)
        self.assertEqual(kq['ket_luan'], 'yeu')

    def test_R5_snr_uoc_luong(self):
        # SNR ước lượng (công suất đoạn có khung / đoạn lặng) sai < 3 dB so với SNR đặt.
        for snr in (10, 20, 30):
            kq = kiem_rx.phan_tich(ban_ghi(0.05, snr), TX)
            self.assertLess(abs(kq['snr_db'] - snr), 3, f'SNR đặt {snr}, đo {kq["snr_db"]:.1f}')

    def test_R6_file_le_byte(self):
        # File Sink dừng giữa mẫu: bỏ phần lẻ, không lỗi.
        import tempfile
        x = ban_ghi(0.05, 20, n=100_000)
        with tempfile.NamedTemporaryFile(suffix='.dat', delete=False) as f:
            f.write(x.tobytes() + b'\x01\x02\x03')
        try:
            self.assertEqual(len(kiem_rx.doc_file(f.name)), 100_000)
        finally:
            os.remove(f.name)


if __name__ == '__main__':
    unittest.main()
