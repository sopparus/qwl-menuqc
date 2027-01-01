"""genfly.py <bsp>... : where the flyover starts on each map (its info_intermission, else its first deathmatch spawn) and how far ahead of it is free, as menu/src/fly.qc.
A map in the table already and not given keeps its line."""
import struct, sys, re, pathlib, math
OUT = pathlib.Path.home()/'qwl-menuqc/menu/src/fly.qc'
def room(b, spot):      # units ahead till a wall, 48 short of it, 140 at most; the camera glides that far
    l = [struct.unpack('<2i', b[4+i*8:12+i*8]) for i in range(15)]; v = struct.unpack('<i', b[:4])[0]
    if v != 29: return 0
    pl = lambda i: struct.unpack('<4f', b[l[1][0]+i*20:l[1][0]+i*20+16]); nd = lambda i: struct.unpack('<i2h', b[l[5][0]+i*24:l[5][0]+i*24+8]); lf = lambda i: struct.unpack('<i', b[l[10][0]+i*28:l[10][0]+i*28+4])[0]
    root = struct.unpack('<4i', b[l[14][0]+36:l[14][0]+52])[0]; p, y = (math.radians(x) for x in spot[3:5]); f = (math.cos(p)*math.cos(y), math.cos(p)*math.sin(y), -math.sin(p))
    def solid(q):
        n = root
        while n >= 0: k, a, c = nd(n); e = pl(k); n = a if sum(x*z for x, z in zip(q, e)) >= e[3] else c
        return lf(-n-1) == -2
    for d in range(189):
        if solid([o + x*d for o, x in zip(spot, f)]): return max(0, d - 48)
    return 140
seen = {}
for f in sys.argv[1:]:
    p = pathlib.Path(f); n = p.stem.lower()
    if n in seen or not re.fullmatch(r'[a-z0-9_-]+', n): continue
    b = p.read_bytes()
    if len(b) < 12: continue
    o, l = struct.unpack('<2i', b[4:12]); t = b[o:o+l].decode('latin1'); spot = spawn = None
    for e in re.findall(r'\{(.*?)\}', t, re.S):
        d = dict(re.findall(r'"([^"]*)"\s+"([^"]*)"', e)); org = [float(x) for x in d.get('origin', '').split()]
        if len(org) != 3: continue
        yaw = float(d.get('angle', 0) or 0)
        if d.get('classname') == 'info_intermission':
            m = [float(x) for x in d.get('mangle', f'0 {yaw} 0').split()]; spot = org + (m + [0, 0])[:2]; break
        if d.get('classname') == 'info_player_deathmatch' and not spawn: spawn = org[:2] + [org[2] + 22 + 24, 10, yaw]
    s = spot or spawn
    if s: seen[n] = ' '.join('%g' % x for x in s) + ' %g' % room(b, s)
for n, v in re.findall(r'm == "([^"]*)"\) return "([^"]*)"', OUT.read_text()): seen.setdefault(n, v if len(v.split()) > 5 else v + ' 0')
out = ['// where the flyover starts, by map: x y z, pitch yaw, how far on it may go (tools/genfly.py, from the maps)', 'string(string m) FlySpot = {']
out += [f'\tif (m == "{n}") return "{v}";' for n, v in sorted(seen.items())] + ['\treturn "";', '};']
OUT.write_text('\n'.join(out) + '\n'); print(len(seen), ' '.join(sorted(seen)))
