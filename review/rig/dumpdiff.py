"""dumpdiff.py [-t|-p] <page>...: what differs between the original's drawing and ours (run/dump/{o,v}/<page>.txt, by dumps.py), in the window's pixels: -t texts only, -p pictures only"""
import sys, os, re
D = os.path.expanduser('~/qwl-menuqc/run/dump/'); LIM = float(os.environ.get('LIM', 0.7)); W, H = map(int, os.environ.get('SIZE', '1920x1080').split('x')); MOST = int(os.environ.get('MOST', 60))
class I:
    def __init__(s, l):
        k, x, y, w, h, e, c, a, add, clip, n = l.split('\t', 10); n = re.sub(r'^gfx/(menuqc|qwleague)/', '', n) if k not in 'DB' else n; k, n, c = ('F', 'fill', c) if n == 'solid-white' and k == 'P' else (k, 'glow-white', '255 59 31') if n == 'glow-accent' and c == '255 255 255' and k == 'P' else (k, re.sub('^clipflat/', 'mapshot/', n) if k == 'P' else n, c); s.k = k; s.x, s.y, s.w, s.h, s.e, s.a = map(float, (x, y, w, h, e, a)); s.c = tuple(map(int, c.split())); s.add = int(float(add)); s.clip = tuple(map(float, clip.split())); s.n = n; s.m = None
        if s.k == 'L':      # (a line: from here to there, so wide: the box it fills)
            x, y, w, h, e = s.x, s.y, s.w, s.h, max(1, s.e); s.x = min(x, x + w) - e / 2; s.y = min(y, y + h) - e / 2; s.w = abs(w) + e; s.h = abs(h) + e
    def seen(s):
        x0, y0, x1, y1 = s.x, s.y, s.x + s.w, s.y + (s.h if s.k not in 'DB' else s.h * .72)
        if s.clip[0]: x0, y0, x1, y1 = max(x0, s.clip[1]), max(y0, s.clip[2]), min(x1, s.clip[3]), min(y1, s.clip[4])
        return min(x1, W) - max(x0, 0) > .4 and min(y1, H) - max(y0, 0) > .4 and s.a > .012
    def noise(s): return s.n.startswith(('mote-', 'aura-', 'facet-soft', 'edge-beam')) or s.n in ('facet-up', 'facet-down', 'ui-cursor', 'topbar-play-aura', 'stage-poly-facets') or s.n == 'glow-white' and s.w < 32 and s.c[0] == 255 and 185 < s.c[1] < 242 and s.c[2] < 215 or s.n.startswith('ramp-x') and s.c == (24, 24, 27) or s.k == 'F' and s.w > W - 2 and s.c[0] < 6 and s.a > .99 or s.n.startswith('ramp-x') and s.y < 20 or s.n == 'glow-white' and s.y < -85 and s.w > 600 and s.w < 612 or s.n == 'glow-white' and s.add and s.c in ((255, 138, 60), (255, 216, 160)) or s.n.startswith('mapshot/') and s.h < 3.6 or s.n == 'glint'
    def say(s): return f'{s.k} {s.n[:46]!r} {s.x:.1f},{s.y:.1f} {s.w:.1f}x{s.h:.1f} e{s.e:g} #{"%02x%02x%02x" % s.c} a{s.a:.2f}{" +" if s.add else ""}'
def band(s): return s.c == (9, 9, 10) and 94 < s.y < 98 and 50 < s.h < 53
def load(f):
    L = [I(l) for l in open(f, encoding='latin1').read().split('\n')[1:] if l.count('\t') >= 10]
    if '/mf-' in f:      # a match's screen lies over the page: only what's on the last ground laid over it all
        k = max([i for i, s in enumerate(L) if s.k == 'F' and s.n == 'fill' and s.a > .93 and not s.clip[0] and s.w > W - 2 and s.h > H - 2] or [0]); L = L[k:]
        if 'FUSE' not in os.environ: L = [i for i in L if not (i.n == 'fuse-flare' or i.k == 'F' and i.w < 3 and 10 < i.h < 11 or i.n == 'glow-white' and i.add and i.w < 40 and i.c in ((255, 90, 60), (255, 255, 255)))]      # (the burning line's steps, its sparks: FUSE=1 has them)
    return [i for i in L if i.seen() and not i.noise() and not band(i)]
AL = {'glow-accent': 'glow-white', 'rr-accent': 'rr-accent'}
def base(n): n = re.sub(r'^gfx/(menuqc|qwleague)/', '', n); n = re.sub(r'\.(png|jpg|tga)$', '', n); return AL.get(n, n)
def diff(o, v):
    out = []; tx = o.k in 'DB'
    for q, a, b, lim in (('x', o.x, v.x, LIM), ('y', o.y, v.y, LIM), ('b', o.w, v.w, LIM * (1.4 if tx else 1)), ('h', o.h, v.h, .3 if tx else LIM)):
        if abs(a - b) > lim: out.append(f'{q} {a:.1f}>{b:.1f}')
    if tx and abs(o.e - v.e) > .006: out.append(f'gate {o.e:g}>{v.e:g}')
    if o.k == v.k == 'N' and abs(o.e - v.e) > .8: out.append(f'radius {o.e:g}>{v.e:g}')
    if o.k != v.k: out.append(f'typ {o.k}>{v.k}')
    if tx and o.n != v.n and ' AGO' not in o.n.upper(): out.append(f'text {o.n[:40]!r}>{v.n[:40]!r}')
    if not tx and base(o.n) != base(v.n): out.append(f'frame {base(o.n)}>{base(v.n)}')
    if max(abs(p - q) for p, q in zip(o.c, v.c)) > 3: out.append('colour #%02x%02x%02x' % o.c + '>#%02x%02x%02x' % v.c)
    if abs(o.a - v.a) > .025: out.append(f'alpha {o.a:.2f}>{v.a:.2f}')
    if o.add != v.add: out.append(f'light {o.add}>{v.add}')
    return out
def pair(O, V, near, key):      # each to its likeliest: the nearest first
    c = []
    by = {}
    for v in V: by.setdefault(key(v), []).append(v)
    for o in O:
        for v in by.get(key(o), ()): 
            d = near(o, v)
            if d is not None: c.append((d, id(o), id(v), o, v))
    c.sort(key=lambda t: t[:3])
    for d, _, _, o, v in c:
        if o.m is None and v.m is None: o.m = v; v.m = o
def main(names, what):
    for n in names:
        try: O = load(f'{D}o/{n}.txt'); V = load(f'{D}v/{n}.txt')
        except OSError as x: print(n, x); continue
        print(f'== {n}: {len(O)} / {len(V)}')
        for t in what:
            A = [i for i in O if (i.k in 'DB') == (t == 't')]; B = [i for i in V if (i.k in 'DB') == (t == 't')]
            if t == 't':
                pair(A, B, lambda o, v: abs(o.x - v.x) + 2 * abs(o.y - v.y) + 3 * abs(o.h - v.h), lambda i: re.sub(r'\d+ (H|MIN|M|D|DAYS|HOURS|MINUTES) AGO', 'N AGO', i.n.strip().upper()))
            else:
                far = lambda o, v: (lambda d: d if d < 24 + .12 * (o.w + o.h) else None)(abs(o.x - v.x) + abs(o.y - v.y) + abs(o.w - v.w) + abs(o.h - v.h) + 4 * (max(abs(p - q) for p, q in zip(o.c, v.c)) > 12) + 4 * abs(o.a - v.a))
                pair(A, B, far, lambda i: base(i.n)); pair([i for i in A if not i.m], [i for i in B if not i.m], lambda o, v: (lambda d: d if d < 8 + .03 * (o.w + o.h) else None)(abs(o.x - v.x) + abs(o.y - v.y) + abs(o.w - v.w) + abs(o.h - v.h)), lambda i: 0)
            k = 0; same = {}
            for o in A:
                if o.m:
                    d = diff(o, o.m)
                    if d: same.setdefault('; '.join(d), []).append(o)
            for d, L in same.items():      # (the same thing many times over: once)
                for o in (L if len(L) < 5 else L[:2]): k += 1; k <= MOST and print('  ', f'{o.k} {o.n[-40:]!r} @{o.x:.0f},{o.y:.0f} {o.w:.0f}x{o.h:.0f}:', d, f'(x{len(L)})' if len(L) > 4 else '')
            if k > MOST: print('   ... and', k - MOST, 'to')
            for who, L in (('ONLY ORIG', A), ('ONLY OURS ', B)):
                L = [i for i in L if not i.m]
                for i in L[:MOST]: print('  ', who, i.say())
                if len(L) > MOST: print('  ', who, '... and', len(L) - MOST, 'to')
if __name__ == '__main__':
    a = sys.argv[1:]; w = [x[1] for x in a if x[0] == '-'] or ['t', 'p']; main([x for x in a if x[0] != '-'], w)
