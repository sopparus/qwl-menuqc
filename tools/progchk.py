"""progchk.py <file.dat>...: what ezQuake checks of a client module before it takes it (functions' locals within the globals)"""
import struct, sys
for n in sys.argv[1:]:
    d = open(n, 'rb').read(); h = struct.unpack('<15i', d[:60]); of, nf = h[8:10]; so = h[10]; bad = []
    for i in range(nf):
        first, parm, loc, prof, nm, fl, np = struct.unpack('<7i', d[of+i*36:of+i*36+28]); name = d[so+nm:d.index(b'\0', so+nm)].decode('latin1')
        if parm < 0 or loc < 0 or parm + loc > h[13]: bad.append((i, name, parm, loc, h[13]))
    print(n.split('/')[-1], 'version', h[0], nf, 'functions', h[13], 'globals', 'BAD ' + str(bad) if bad else 'ok')
