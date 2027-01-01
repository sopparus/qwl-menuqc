#!/usr/bin/env python3
"""datfn.py: builtins the compiled menu calls, any it never defined, and its size"""
import struct, os
d = open(os.path.expanduser('~/qwl-menuqc/menu/menu.dat'), 'rb').read()
v, crc, os_, ns, og, ng, ofl, nf, of, nfn, ost, nst, oglob, nglob = struct.unpack('<14i', d[:56])
S = lambda o: d[ost + o:d.index(b'\0', ost + o)].decode('latin1')
print('statements', ns, 'functions', nfn, 'globals', nglob, 'of 65536')
for i in range(1, nfn):
    fs, ps, lo, pr, n, fi, np = struct.unpack('<7i', d[of + i*36:of + i*36 + 28])
    if fs == -1 or (fs == 0 and not S(n).startswith(('itof', 'ftoi', 'json'))): print('UNDEFINED', S(n), fs)
G = lambda i: struct.unpack('<i', d[oglob + 4*i:oglob + 4*i + 4])[0]
for i in range(ng):
    t, o, n = struct.unpack('<HHi', d[og + 8*i:og + 8*i + 8])
    if t & 0x7fff == 6 and G(o) <= 0 and not S(n).startswith('.'): print('FUNCTION WITHOUT A BODY', S(n), G(o))
names = {}
fns = []
for i in range(nfn):
    fs, ps, lo, pr, n, fi, np = struct.unpack('<7i', d[of + i*36:of + i*36 + 28]); fns.append((fs, S(n)))
for i in range(ns):
    op, a, b, c = struct.unpack('<HHHH', d[os_ + 8*i:os_ + 8*i + 8])
    if 51 <= op <= 59 and not 0 < G(a) < nfn:
        who = max((f for f in fns if 0 < f[0] <= i), default=(0, '?')); names.setdefault(who[1], set()).add((a, G(a)))
for k, v in names.items(): print('BAD CALL in', k, v)
