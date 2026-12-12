#!/usr/bin/env python3
# kiem_rx.py  Kiểm nhanh rx.dat ngay trên Ubuntu (không cần MATLAB) để chỉnh gain trước khi
# chép file sang Windows chạy thu_file.m. Không giải bit; chỉ trả lời: có tín hiệu không,
# có bão hoà không, thấy bao nhiêu khung, SNR thô bao nhiêu.
#   python 03_phan-cung-usrp/kiem_rx.py                    (mặc định 05_du-lieu/iq-tho/rx.dat)
#   python 03_phan-cung-usrp/kiem_rx.py duong/dan/rx_lan2.dat
import argparse, os
import numpy as np

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FS = 100e6 / 13          # tốc độ mẫu bo đã chốt
N_LANG = 76923           # số mẫu 0 đầu tx.dat (10 ms), ghi_tx_file.m
L_PRE = 548              # preamble ZC [CP36; z; z], taoPreamble.m
NGUONG_BH = 1e-3         # như thu_file.m: > 0.1% mẫu chạm biên là bão hoà
NGUONG_RMS = 1e-3        # như HANDOFF: RMS < 0.001 là quá yếu


def doc_file(ten):
    # File Sink có thể dừng giữa một mẫu: bỏ phần lẻ cuối không đủ 8 byte (như docFileIQ.m).
    b = np.fromfile(ten, dtype=np.uint8)
    return b[:8 * (len(b) // 8)].view(np.complex64)


def tim_khung(x, ref, nguong=0.5):
    # Tương quan chuẩn hoá với preamble lấy thẳng từ tx.dat (loopback 1 bo: CFO ~ 0 nên đủ).
    # Dùng FFT theo khối để 2 triệu mẫu vẫn chạy trong vài giây.
    L = len(ref)
    nfft = 1 << 18
    buoc = nfft - L + 1
    R = np.conj(np.fft.fft(ref, nfft))
    e = np.concatenate([[0], np.cumsum(np.abs(x) ** 2)])
    m = np.zeros(max(len(x) - L + 1, 0))
    for d in range(0, len(m), buoc):
        k = x[d:d + nfft]
        c = np.fft.ifft(np.fft.fft(k, nfft) * R)[:min(buoc, len(m) - d)]
        m[d:d + len(c)] = np.abs(c)
    nang = np.sqrt(np.maximum(e[L:L + len(m)] - e[:len(m)], 1e-30))
    m = m / (np.linalg.norm(ref) * nang)
    # Đỉnh: vượt ngưỡng và lớn nhất trong vùng +-4000 mẫu (khung dài 8228).
    vi_tri = []
    for i in np.flatnonzero(m > nguong):
        if vi_tri and i - vi_tri[-1] < 4000:
            if m[i] > m[vi_tri[-1]]:
                vi_tri[-1] = i
        else:
            vi_tri.append(i)
    return np.array(vi_tri, dtype=int), m


def phan_tich(x, tx):
    x = np.asarray(x, dtype=np.complex64)
    ref = tx[N_LANG:N_LANG + L_PRE].astype(np.complex128)
    bh = np.mean(np.maximum(np.abs(x.real), np.abs(x.imag)) >= 0.99)
    vi_tri, _ = tim_khung(x.astype(np.complex128), ref)

    # SNR thô: công suất khối 1000 mẫu, đoạn có khung (phân vị 90) so với nền nhiễu (phân vị 10).
    # Đoạn lặng 10 ms trong mỗi vòng lặp tx.dat cho nền nhiễu thật của bo.
    k = len(x) // 1000
    p = np.sort(np.mean(np.abs(x[:k * 1000].reshape(k, 1000)) ** 2, axis=1)) if k else np.array([0.0])
    p_nen, p_cao = p[int(0.1 * (len(p) - 1))], p[int(0.9 * (len(p) - 1))]
    snr = 10 * np.log10(max(p_cao - p_nen, 1e-30) / max(p_nen, 1e-30))

    if bh > NGUONG_BH:
        ket_luan = 'bao_hoa'
    elif len(vi_tri) == 0:
        ket_luan = 'khong_co_khung'
    elif np.sqrt(np.mean(np.abs(x) ** 2)) < NGUONG_RMS:
        ket_luan = 'yeu'
    else:
        ket_luan = 'tot'
    return dict(so_mau=len(x), rms=float(np.sqrt(np.mean(np.abs(x) ** 2))),
                dinh=float(np.max(np.maximum(np.abs(x.real), np.abs(x.imag)))) if len(x) else 0.0,
                bao_hoa=float(bh), so_khung=len(vi_tri), vi_tri=vi_tri,
                snr_db=float(snr), ket_luan=ket_luan)


LOI_KHUYEN = {
    'bao_hoa': 'ADC bão hoà: giảm gain RX (hoặc TX) 5 dB rồi ghi lại.',
    'khong_co_khung': 'Không thấy khung: kiểm bên phát có chạy, cùng fc, cáp/suy hao, samp_rate = 100e6/13; '
                      'rồi tăng gain TX/RX từng 5 dB.',
    'yeu': 'Tín hiệu yếu (RMS < 0.001): tăng gain TX/RX từng 5 dB.',
    'tot': 'Ổn: chép file sang Windows chạy thu_file.m. Nếu EVM > 15% mà chưa bão hoà thì tăng gain tiếp.',
}


def main():
    ap = argparse.ArgumentParser(description='Kiểm nhanh file thu rx.dat (fc32) từ N210.')
    ap.add_argument('file', nargs='?', default=os.path.join(GOC, '05_du-lieu', 'iq-tho', 'rx.dat'))
    ap.add_argument('--tx', default=os.path.join(GOC, '05_du-lieu', 'iq-tho', 'tx.dat'))
    a = ap.parse_args()
    kq = phan_tich(doc_file(a.file), np.fromfile(a.tx, dtype=np.complex64))
    print(f'{os.path.basename(a.file)}: {kq["so_mau"]} mẫu ({kq["so_mau"] / FS * 1e3:.1f} ms ở 100/13 MS/s)')
    print(f'RMS {kq["rms"]:.4f}, đỉnh |I|,|Q| {kq["dinh"]:.3f}, mẫu chạm biên {100 * kq["bao_hoa"]:.3f}%')
    print(f'Tìm thấy {kq["so_khung"]} khung, SNR thô ~ {kq["snr_db"]:.1f} dB')
    print('=> ' + LOI_KHUYEN[kq['ket_luan']])


if __name__ == '__main__':
    main()
