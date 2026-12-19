# Máy thu (B, C)

Luồng xử lý MIMO 2x2:

`rx0.dat, rx1.dat` → `tiLeBaoHoa` → `[T1] canHaiAnten` → `[T3] layKhungTuDong` (`dongBoCFO` + `buCFO` + lọc đỉnh preamble) → `ofdmDemod` → `[T2] uocLuongKenh` (DMRS OCC + `movmean`) → `canBang` (ZF) → `buPhaCPE` → `qamDemod` → bit + `doSNR` + `cond(H)`.

Xem chi tiết sơ đồ khối, giải thích nguyên lý từng khối và số liệu đo thật tại: [SO-DO-VA-GIAI-THICH-MAY-THU.md](SO-DO-VA-GIAI-THICH-MAY-THU.md).
