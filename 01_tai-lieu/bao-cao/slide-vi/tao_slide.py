# Tạo slide thuyết trình SISO-OFDM từ template HUST (số liệu theo ../latex-vi/BaoCao_SISO-OFDM_5G-NR.tex).
#   python tao_slide.py <template.pptx> <file_ra.pptx>
# Giữ trang tiêu đề (slide 3) và trang cảm ơn (slide 13) của template; slide mới dùng layout của template.
import copy, os, sys
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from PIL import Image

TPL, OUT = sys.argv[1], sys.argv[2]
REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
HINH = REPO + '/06_ket-qua/hinh/'
ANH = REPO + '/log/20261221_siso-ofdm-1bo-anten-144MHz/anh/'
ANH2 = REPO + '/log/20261222_doi-chieu-mo-phong/anh/'
DO, XAM, TRANG = RGBColor(0xBE, 0x1E, 0x2D), RGBColor(0x40, 0x40, 0x40), RGBColor(255, 255, 255)
HONG, VANG = RGBColor(0xFB, 0xEC, 0xEE), RGBColor(0xFD, 0xF1, 0xD8)

p = Presentation(TPL)
L_ND, L_MUC = p.slide_layouts[1], p.slide_layouts[5]
SO_MAU = len(p.slides)


def dat(sh, x, y, w, h):
    sh.left, sh.top, sh.width, sh.height = [Inches(v) for v in (x, y, w, h)]


def chu(tf, dong, co):
    tf.clear(); tf.word_wrap = True
    for i, d in enumerate(dong):
        para = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        para.space_after = Pt(8)
        # **đậm** ở đầu dòng: "nhãn|phần còn lại"
        for k, m in enumerate(d.split('|', 1)):
            r = para.add_run(); r.text = m; r.font.size = Pt(co)
            r.font.bold = (k == 0 and '|' in d)


def anh(s, ten, x, y, w, h, mo_ta):
    """Chèn ảnh vừa khung, giữ tỉ lệ, căn giữa; mo_ta là chữ thay thế cho trình đọc màn hình."""
    W, H = Image.open(ten).size
    k = min(w / W, h / H)
    pic = s.shapes.add_picture(ten, Inches(x + (w - W*k)/2), Inches(y + (h - H*k)/2), Inches(W*k), Inches(H*k))
    pic._element.nvPicPr.cNvPr.set('descr', mo_ta)


def so_trang(s):
    # add_slide không chép ô số trang của layout, nên chép tay để số trang hiện như template.
    for sh in s.slide_layout.placeholders:
        if sh.placeholder_format.idx == 12:
            s.shapes._spTree.append(copy.deepcopy(sh._element))


def nd(tieu_de, dong=None, khung=None, co=20):
    s = p.slides.add_slide(L_ND)
    s.shapes.title.text = tieu_de
    ph = s.placeholders[13]
    if dong:
        dat(ph, *khung); chu(ph.text_frame, dong, co)
    else:
        ph._element.getparent().remove(ph._element)
    so_trang(s)
    return s


def muc(tieu_de, dong):
    s = p.slides.add_slide(L_MUC)
    s.shapes.title.text = tieu_de
    chu(s.placeholders[13].text_frame, dong, 22)
    so_trang(s)


def hop(s, x, y, w, h, dong, co=16, nen=HONG, mau=XAM, dam_dau=True, can=PP_ALIGN.CENTER):
    b = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    b.adjustments[0] = 0.1 / min(w, h)   # góc bo như nhau ở mọi cỡ hộp
    b.fill.solid(); b.fill.fore_color.rgb = nen; b.line.fill.background(); b.shadow.inherit = False
    tf = b.text_frame; tf.word_wrap = True; tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    for i, d in enumerate(dong):
        para = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        para.alignment = can
        r = para.add_run(); r.text = d; r.font.size = Pt(co); r.font.color.rgb = mau
        r.font.bold = dam_dau and i == 0


def so_lon(s, x, y, w, so, nhan):
    b = s.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(1.4)); tf = b.text_frame; tf.word_wrap = True
    for t, co, mau, dam in ((so, 40, DO, True), (nhan, 16, XAM, False)):
        para = tf.paragraphs[0] if t is so else tf.add_paragraph()
        r = para.add_run(); r.text = t; r.font.size = Pt(co); r.font.color.rgb = mau; r.font.bold = dam


def mui_ten(s, x, y, w, h, loai=MSO_SHAPE.RIGHT_ARROW):
    a = s.shapes.add_shape(loai, Inches(x), Inches(y), Inches(w), Inches(h))
    a.fill.solid(); a.fill.fore_color.rgb = DO; a.line.fill.background(); a.shadow.inherit = False


def bang(s, dl, x, y, cot, co=16, cao=0.5, dam_cuoi=False):
    t = s.shapes.add_table(len(dl), len(cot), Inches(x), Inches(y), Inches(sum(cot)), Inches(cao*len(dl))).table
    for j, w in enumerate(cot): t.columns[j].width = Inches(w)
    for i, hang in enumerate(dl):
        for j, v in enumerate(hang):
            c = t.cell(i, j); c.vertical_anchor = MSO_ANCHOR.MIDDLE
            c.fill.solid(); c.fill.fore_color.rgb = DO if i == 0 else (HONG if i % 2 == 0 else TRANG)
            r = c.text_frame.paragraphs[0].add_run(); r.text = v; r.font.size = Pt(co)
            r.font.color.rgb = TRANG if i == 0 else XAM
            r.font.bold = i == 0 or j == 0 or (dam_cuoi and i == len(dl) - 1)


# ---- Trang tiêu đề ----
o = [sh for sh in p.slides[2].shapes if sh.has_text_frame and sh.text_frame.text.strip() and not sh.is_placeholder]
for sh, dong, co, y, h in ((o[0], ['HỆ THỐNG SISO-OFDM', 'THEO CHUẨN 5G NR', 'TRÊN BO MẠCH USRP N210'], 32, 1.9, 1.5),
                           (o[1], ['ET4240E – Truyền thông vô tuyến · Mã lớp 175825', 'GVHD: PGS. TS. Nguyễn Văn Đức',
                                   'Nguyễn Minh Nhật · Nguyễn Chí Thành', 'Đỗ Đức Thiện · Lê Triệu Hưng'], 18, 3.7, 1.8)):
    mau = copy.deepcopy(sh.text_frame.paragraphs[0].runs[0]._r.rPr)
    sh.text_frame.text = dong[0]
    for d in dong[1:]: sh.text_frame.add_paragraph().text = d
    for para in sh.text_frame.paragraphs:
        for r in para.runs:
            if r._r.rPr is not None: r._r.remove(r._r.rPr)
            r._r.insert(0, copy.deepcopy(mau)); r.font.size = Pt(co)
    sh.text_frame.word_wrap = True; sh.top, sh.height = Inches(y), Inches(h)

# ---- Mở đầu ----
s = nd('Tóm tắt kết quả',
       ['Thu phát bằng một bo N210 và hai anten VERT400 ở 144 MHz',
        'Các bit lỗi đều nằm ở một sóng mang con bị nhiễu bên ngoài',
        'Bỏ 3 sóng mang con gần vạch nhiễu, EVM đo được là 8,13%, mô phỏng là 8,27%'], (0.6, 3.6, 12.0, 2.8))
so_lon(s, 0.7, 1.6, 3.9, '119 slot', 'giải được từ bản ghi 120 ms')
so_lon(s, 4.8, 1.6, 3.9, '9,7%', 'EVM trung bình, ngưỡng nhóm đặt 15%')
so_lon(s, 8.9, 1.6, 3.9, '2,96·10⁻⁴', 'BER thô, chưa có mã sửa lỗi')

s = nd('Mục tiêu đề tài')
for i, (a, b) in enumerate((('1. Viết chuỗi phát – thu', 'Lưới 24 PRB, slot 14 symbol, DMRS theo TS 38.211, QPSK và 16QAM'),
                            ('2. Mô phỏng', 'Nhiễu, đa đường, lệch thời gian, lệch tần số, giới hạn DAC'),
                            ('3. Đo trên bo N210', 'Truyền qua anten ở 144 MHz, đo BER và EVM (yêu cầu EVM dưới 15%)'),
                            ('4. So sánh', 'So kết quả đo với mô phỏng ở cùng SNR'))):
    hop(s, 0.7 + 6.15*(i % 2), 1.5 + 2.5*(i // 2), 5.8, 2.15, [a, b], 20)

s = nd('Phân chia công việc')
bang(s, [['Thành viên', 'Phụ trách'],
         ['Lê Triệu Hưng', 'Máy phát: điều chế, xếp lưới, DMRS, IFFT và CP, preamble, biên độ phát'],
         ['Nguyễn Chí Thành', 'Máy thu, phần đồng bộ: tìm khung, bù CFO, bù pha theo symbol'],
         ['Đỗ Đức Thiện', 'Máy thu, phần giải mã: FFT, ước lượng kênh, cân bằng, giải điều chế, EVM/BER'],
         ['Nguyễn Minh Nhật', 'Kênh mô phỏng, chạy bo, thí nghiệm, phân tích lỗi, đối chiếu, tích hợp, báo cáo']],
     0.6, 1.6, [3.0, 9.1], 18, 0.85)

# ---- 1. Hệ thống ----
muc('1. Thiết kế hệ thống', ['Lưới tài nguyên 5G NR', 'Chuỗi phát – thu', 'Phần cứng và lấy mẫu dưới'])

s = nd('Lưới tài nguyên 5G NR',
       ['24 PRB, 288 sóng mang con, 14 symbol mỗi slot', 'DMRS ở symbol thứ 3, dùng để ước lượng kênh', 'Một slot có 7488 bit khi dùng QPSK',
        'Trên bo Δf = 16,276 kHz, khác 15 kHz của chuẩn do giới hạn tốc độ mẫu'], (0.5, 1.4, 5.6, 5.0))
anh(s, HINH + 'buoc2b_luoi-dmrs.png', 6.3, 1.3, 6.6, 5.2, 'Lưới tài nguyên một slot: dữ liệu và DMRS')

s = nd('Sơ đồ khối hệ thống')
tren = [['Bit → QAM'], ['Xếp lưới,', 'chèn DMRS'], ['IFFT,', 'thêm CP'], ['Thêm preamble,', 'nhân g']]
duoi = [['Bù pha,', 'giải điều chế'], ['Ước lượng LS,', 'cân bằng ZF'], ['Bỏ CP, FFT'], ['Tìm khung,', 'bù CFO']]
for i in range(4):
    x = 0.7 + 3.1*i
    hop(s, x, 1.5, 2.6, 1.1, tren[i], 18, dam_dau=False); hop(s, x, 5.1, 2.6, 1.1, duoi[i], 18, dam_dau=False)
    if i < 3:
        mui_ten(s, x + 2.68, 1.93, 0.34, 0.24); mui_ten(s, x + 2.68, 5.53, 0.34, 0.24, MSO_SHAPE.LEFT_ARROW)
mui_ten(s, 11.18, 2.72, 0.24, 0.42, MSO_SHAPE.DOWN_ARROW); mui_ten(s, 11.18, 4.56, 0.24, 0.42, MSO_SHAPE.DOWN_ARROW)
hop(s, 0.7, 3.25, 11.9, 1.2, ['Kênh truyền', 'Mô phỏng hoặc bo USRP N210 và anten'], 20, VANG)

s = nd('Phần cứng',
       ['Card Basic TX/RX không có bộ trộn và bộ khuếch đại nên chỉ dùng ở tần số thấp',
        'Thu bằng lấy mẫu dưới, ADC 100 MS/s, 144 MHz gập về 144 − 100 = 44 MHz, không đảo phổ'], (0.5, 1.4, 5.7, 4.0))
bang(s, [['Thành phần', 'Cấu hình'], ['Bo', 'Một USRP N210 r4'], ['Anten', '2 × VERT400, cách khoảng 10 cm'],
         ['Tần số', 'Phát 144 MHz, thu 44 MHz'], ['Tốc độ mẫu', '8,333 MS/s'],
         ['Chạy bo', 'Ubuntu, GNU Radio, UHD'], ['Xử lý', 'MATLAB R2025a']], 6.5, 1.6, [2.0, 4.3], 18, 0.62)

# ---- 2. Mô phỏng ----
muc('2. Mô phỏng SISO', ['Kênh AWGN và kênh đa đường', 'Đồng bộ khung và bù CFO'])

s = nd('BER trên kênh AWGN và kênh TDL-C',
       ['AWGN: sai lệch so với lý thuyết dưới 0,3 dB, 16QAM cần SNR cao hơn QPSK khoảng 7 dB',
        'TDL-C: ước lượng kênh LS cần thêm khoảng 3 dB so với khi biết kênh'], (0.5, 1.25, 12.2, 1.3), 18)
anh(s, HINH + 'buoc2a_ber-theo-snr.png', 0.5, 2.6, 6.0, 4.0, 'BER theo SNR trên kênh AWGN')
anh(s, HINH + 'buoc2b_ber-theo-snr.png', 6.8, 2.6, 6.0, 4.0, 'BER theo SNR trên kênh TDL-C')

s = nd('Đồng bộ khung và bù CFO',
       ['Tìm khung bằng preamble Zadoff-Chu, không bắt nhầm lần nào trong 1000 lần thử ở 10 dB',
        'CFO ±14 kHz: sau khi bù CFO và bù pha, BER QPSK ở 18 dB gấp 1,03 lần khi không có CFO'], (0.5, 1.25, 12.2, 1.3), 18)
anh(s, HINH + 'buoc2c_tuong-quan.png', 0.5, 2.6, 6.0, 4.0, 'Tương quan với preamble')
anh(s, HINH + 'buoc2d_ber-cfo.png', 6.8, 2.6, 6.0, 4.0, 'BER khi có CFO, có và không bù pha')

# ---- 3. Bo thật ----
muc('3. Kết quả đo trên bo', ['Kiểm tra đường truyền', 'Kết quả EVM và BER', 'So sánh với mô phỏng'])

s = nd('Kiểm tra đường truyền bằng sóng sin',
       ['Có anten: thu được vạch sin ở 44,1 MHz, cao hơn nền khoảng 57 dB',
        'Tháo anten thu: vạch sin giảm ít nhất 50 dB, hai vạch nhiễu 40,4 và 41,65 MHz cũng mất'], (0.5, 1.25, 12.2, 1.3), 18)
anh(s, ANH + 'B3_pho-sin-144MHz.png', 0.5, 2.6, 6.0, 4.0, 'Phổ khi phát sóng sin, có anten thu')
anh(s, ANH + 'B3b_pho-thao-anten-RF2.png', 6.8, 2.6, 6.0, 4.0, 'Phổ khi tháo anten thu')

s = nd('Chòm sao trước và sau cân bằng',
       ['Trước cân bằng, các điểm nằm trên vòng tròn do pha kênh thay đổi theo tần số',
        'Sau cân bằng, EVM của slot đầu tiên là 9,5%'], (0.5, 1.25, 12.2, 1.2), 18)
anh(s, ANH + 'B8_chom-sao-truoc-sau.png', 1.6, 2.45, 10.1, 4.2, 'Chòm sao trước và sau cân bằng')

s = nd('EVM và BER')
anh(s, ANH + 'B8_evm-theo-slot.png', 0.4, 1.3, 8.2, 5.3, 'EVM và bit lỗi theo slot')
so_lon(s, 9.0, 1.6, 3.9, '9,7%', 'EVM trung bình, từng slot 8,0–14,7%')
so_lon(s, 9.0, 3.2, 3.9, '264', 'bit lỗi trên 891 072 bit')
so_lon(s, 9.0, 4.8, 3.9, '2,96·10⁻⁴', 'BER thô')

s = nd('Nguyên nhân gây lỗi bit',
       ['264 bit lỗi đều ở sóng mang con 41,656 MHz', 'Trùng với vạch nhiễu 41,65 MHz đã thấy khi chưa phát', 'EVM của sóng mang con này là 84,7%',
        '287 sóng mang con còn lại không có bit lỗi'], (0.5, 1.4, 5.0, 5.0))
anh(s, ANH + 'B7_loi-theo-song-mang.png', 5.6, 1.3, 7.3, 5.3, 'Bit lỗi và EVM theo sóng mang con')

s = nd('So sánh với mô phỏng ở cùng SNR')
anh(s, ANH2 + 'B2_doi-chieu-mo-phong.png', 0.4, 1.3, 7.0, 5.2, 'EVM theo sóng mang con, bo thật và mô phỏng')
bang(s, [['Chỉ số', 'Đo trên bo', 'Mô phỏng'], ['SNR', '24,18 dB', '24,17 dB'], ['EVM trung bình', '9,68%', '8,23%'],
         ['BER', '2,96·10⁻⁴', '0'], ['EVM, bỏ 3 ô nhiễu*', '8,13%', '8,27%']], 7.6, 1.7, [2.5, 1.4, 1.4], 16, 0.7, True)
b = s.shapes.add_textbox(Inches(7.6), Inches(5.4), Inches(5.3), Inches(0.9)); b.text_frame.word_wrap = True
r = b.text_frame.paragraphs[0].add_run(); r.font.size = Pt(14); r.font.color.rgb = XAM
r.text = '* Trung vị của 285 sóng mang con còn lại. SNR được đo ở các ô ngoài băng tín hiệu.'

# ---- Kết luận ----
s = nd('Hạn chế và hướng phát triển')
hop(s, 0.6, 1.5, 5.9, 4.9, ['Hạn chế', 'Phát và thu trên cùng một bo nên chưa kiểm tra được bù CFO khi đo thật', '',
                            'Hai anten chỉ cách nhau khoảng 10 cm', '',
                            'Mới đo với QPSK, chưa đo 16QAM'], 20, can=PP_ALIGN.LEFT)
hop(s, 6.8, 1.5, 5.9, 4.9, ['Hướng phát triển', 'Đo lại ở 144,2 MHz để tránh vạch nhiễu', '',
                            'Dùng hai bo và đo ở nhiều khoảng cách', '',
                            'Đo 16QAM trên bo', '', 'Bổ sung mã sửa lỗi'], 20, VANG, can=PP_ALIGN.LEFT)

# ---- Sắp lại: tiêu đề, slide mới, cảm ơn; bỏ các slide mẫu còn lại ----
lst = p.slides._sldIdLst
ids = list(lst)
giu = [ids[2]] + ids[SO_MAU:] + [ids[12]]
for e in ids:
    lst.remove(e)
    if e not in giu: p.part.drop_rel(e.rId)
for e in giu: lst.append(e)
p.save(OUT)
print('số slide:', len(p.slides))
