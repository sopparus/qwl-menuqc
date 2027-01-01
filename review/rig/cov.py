"""cov.py: the menu's functions no run has reached (from rig/cov/*.txt), by file."""
import struct, pathlib, sys
Q = pathlib.Path.home()/'qwl-menuqc'; d = (Q/'menu/menu.dat').read_bytes(); hd = struct.unpack('<14i', d[:56]); ofn, nfn, ost = hd[8], hd[9], hd[10]; fn = []
for i in range(1, nfn):
    fs, ps, lo, pr, n, f = struct.unpack('<6i', d[ofn+i*36:ofn+i*36+24]); nm = d[ost+n:d.index(b'\0', ost+n)].decode('latin1'); fl = d[ost+f:d.index(b'\0', ost+f)].decode('latin1')
    if fs > 0: fn.append((nm, fl))
ran = set()
for f in (Q/'review/rig/cov').glob('*.txt'): ran |= set(f.read_text().split('\n'))
tot = {n for n, _ in fn if not n.startswith('Array')}; print(len(tot), 'functions,', len(tot & ran), 'reached'); by = {}
for n, f in fn:
    if n not in ran and not n.startswith('Array'): by.setdefault(f.split('/')[-1], []).append(n)
for f in sorted(by): print(f'{f:16}', ' '.join(sorted(set(by[f])))[:900])
