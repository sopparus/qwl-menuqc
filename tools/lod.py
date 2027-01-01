"""lod.py: what the menu shows small, made small beforehand (the engine shrinks a picture without smoothing it): copies of a half, a quarter, an
eighth and a sixteenth in gfx/qwl/2, 4, 8, 16, averaged as mipmaps are; the corner pictures ("rr-", "rim-"...) in every corner size on one sheet
each, gfx/qwl/n; and menu/src/art.qc, by which the menu knows which there are and those pictures' sizes (asking the engine reads it twice)."""
import sys, os; from pathlib import Path; import numpy as np; from PIL import Image
Q = Path.home()/'qwl-menuqc'; R = Q/'run/art/gfx/qwl'
# a name's beginning, its size, how many copies, 1: kept half a texel inside its edge (it's opaque there: textures go round)
G = [('icon-', 96, 96, 3, 0), ('flag-', 64, 40, 2, 1), ('tier-', 260, 260, 3, 0), ('avatar-atlas', 2048, 1024, 3, 0), ('disc', 256, 256, 4, 0), ('covers/', 600, 800, 3, 1), ('mapshot/', 1280, 720, 4, 1), ('mapcard/', 640, 360, 3, 1),
     ('banner/', 256, 384, 4, 0), ('play/paint-white-', 512, 208, 1, 1), ('play/paint-rise', 512, 300, 1, 1), ('play/squad-', 768, 576, 3, 1), ('play/', 512, 768, 3, 1), ('frames/', 256, 256, 3, 0), ('react/', 72, 72, 3, 0), ('emoji/', 72, 72, 3, 0), ('ach/', 128, 128, 3, 0), ('mastery/', 128, 128, 3, 0), ('items/', 256, 256, 3, 0), ('relics/beta-tester-turn', 3360, 4092, 1, 0), ('relics/', 471, 720, 2, 0),
     ('shop-', 96, 96, 3, 0), ('logo-mark-white', 356, 375, 4, 0), ('rune', 99, 128, 3, 0), ('orb-hud', 256, 128, 2, 0), ('orb-ring', 1024, 512, 2, 0), ('slant-cap-', 96, 256, 4, 0), ('facet-soft-', 634, 565, 2, 0), ('facet-', 1024, 887, 2, 0), ('stage-poly-facets', 1856, 856, 2, 0), ('stage-poly', 600, 430, 2, 1),
     ('dot-tile', 256, 256, 2, 0), ('ring-arc', 2112, 1920, 2, 0), ('topbar-play-aura', 704, 348, 1, 0), ('topbar-play', 553, 197, 1, 0), ('topbar-home', 136, 112, 1, 0), ('tourn/stage-mono', 1920, 760, 0, 1), ('tourn/stage-', 1920, 860, 0, 1), ('tourn/', 600, 760, 2, 0),
     ('ramp-down', 8, 512, 0, 1), ('ramp-up', 8, 512, 0, 1), ('ramp-', 512, 8, 0, 1), ('ramp', 8, 512, 0, 1), ('hwash', 512, 8, 0, 1), ('vwash', 8, 512, 0, 1), ('shade-', 64, 1024, 0, 1), ('line-fade', 1024, 4, 0, 1), ('light-band', 64, 256, 0, 1), ('glow-line', 128, 24, 0, 1), ('glow-white', 256, 160, 0, 1), ('beam-', 48, 256, 0, 1)]
NINE = ['rr-', 'rim-', 'drop-', 'lb-', 'shop-tint-']; ROW = [(32, 0), (28, 98), (24, 184), (20, 258), (18, 320)]; NW, NH = 436, 148

def area(n, m):      # m pixels made of n, each as much of those as it covers
    e = np.arange(m + 1) * n / m; a = np.arange(n); M = np.clip(np.minimum(e[1:, None], a + 1) - np.maximum(e[:-1, None], a), 0, None); return M / M.sum(1, keepdims=True)
def small(im, w, h):
    a = np.asarray(im.convert('RGBA')).astype(np.float64); k = a[..., 3:] / 255; a = np.concatenate([a[..., :3] * k, k * 255], 2)
    if a.shape[0] % h == 0 and a.shape[1] % w == 0: a = a.reshape(h, a.shape[0] // h, w, a.shape[1] // w, 4).mean((1, 3))      # (even: the same, much sooner)
    else: a = np.tensordot(area(a.shape[0], h), a, 1); a = np.tensordot(area(a.shape[1], w), a, ([1], [1])).transpose(1, 0, 2)
    k = a[..., 3:] / 255
    return Image.fromarray(np.round(np.concatenate([np.where(k > 1e-4, a[..., :3] / np.maximum(k, 1e-4), 0), a[..., 3:]], 2)).clip(0, 255).astype('u1'))
def filled(im):      # its see-through corners in the colours next to them (the menu rounds it itself): it can be a JPEG
    a = np.asarray(im).astype(np.float64); k = a[..., 3:] / 255; o = np.zeros((*k.shape[:2], 3)); w = np.zeros_like(k); p = a[..., :3] * k; h, b = k.shape[:2]
    for d in (1, 4, 16):
        if d == 1: q, m = p, k
        else: n_, c_ = max(1, h // d), max(1, b // d); f = lambda x: np.repeat(np.repeat(np.tensordot(area(b, c_), np.tensordot(area(h, n_), x, 1), ([1], [1])).transpose(1, 0, 2), -(-h // n_), 0)[:h], -(-b // c_), 1)[:, :b]; q, m = f(p), f(k)
        t = 1 - w; o += t * np.where(m > .02, q / np.maximum(m, .02), 0) * (m > .02); w += t * (m > .02)
    return Image.fromarray(np.round(o).clip(0, 255).astype('u1'))
def group(n): return next((g for g in G if n.startswith(g[0])), None)
def names(): return sorted(str(f.relative_to(R)) for d in [R, *(x for x in R.iterdir() if x.is_dir() and x.name not in ('2', '4', '8', '16', 'n', 'add', 'stream'))] for f in d.glob('*.png'))
def fresh(o, f): return o.exists() and o.stat().st_mtime >= f.stat().st_mtime
def one(n):
    f = R/n; g = group(n[:-4]); made = 0
    if any(n.startswith(p) for p in NINE):
        o = R/'n'/n
        if fresh(o, f): return 0
        im = Image.open(f).convert('RGBA'); assert im.size == (96, 96), n; s = Image.new('RGBA', (NW, NH))
        for c, x in ROW: s.paste(small(im, 3 * c, 3 * c) if c < 32 else im, (x, 0))
        for c in range(2, 17): s.paste(small(im, 3 * c, 3 * c), (int(1.5 * c * c + .5 * c - 7), 98))
        o.parent.mkdir(exist_ok=True); s.save(o, optimize=True); return 1
    if not g: return 0
    im = None
    for i in range(1, g[3] + 1):
        k = 2 ** i; d = R/str(k)/n
        if any(fresh(d.with_suffix(x), f) for x in ('.png', '.jpg')): continue
        if im is None: im = Image.open(f).convert('RGBA'); solid = g[4] and np.mean(np.asarray(im.getchannel('A')) < 255) < .01
        w = max(1, round(g[1] / k)); h = max(1, round(w * im.height / im.width)); d.parent.mkdir(parents=True, exist_ok=True); s = small(im, w, h); made += 1
        filled(s).save(d.with_suffix('.jpg'), quality=92, subsampling=0) if solid and w > 40 else s.save(d, optimize=True)
    return made
def qc():
    by = {}
    for g in G: by.setdefault(g[0][:2], []).append(g)
    o = ['// Made by tools/lod.py: how big a picture is and the smallest copy of it there is (pic_n: 2, 4, 8, 16: that part of its size; 0: none).', 'float pic_w, pic_h, pic_n, pic_in;      // pic_w 0: not one of these; pic_in 1: opaque to its edge', 'void(float w, float h, float n, float in) PicIs = { pic_w = w; pic_h = h; pic_n = n; pic_in = in; };', 'void(string n) PicKind = {', '\tlocal float c; pic_w = 0; pic_n = 0; pic_in = 0; c = str2chr(n, 0) * 256 + str2chr(n, 1);']
    for k, v in by.items():
        t = ' else '.join(f'if (substring(n, 0, {len(p)}) == "{p}") PicIs({w}, {h}, {2 ** m if m else 0}, {i});' for p, w, h, m, i in v); o.append(f'\tif (c == {ord(k[0]) * 256 + ord(k[1])}) {{ {t} return; }}')
    o += ['};', '']; f = Q/'menu/src/art.qc'; t = '\n'.join(o)
    if not f.exists() or f.read_text() != t: f.write_text(t); print('art.qc written')
if __name__ == '__main__':
    import concurrent.futures as cf
    N = names(); bad = [(n, Image.open(R/n).size) for n in N if (g := group(n[:-4])) and abs(Image.open(R/n).size[0] / Image.open(R/n).size[1] - g[1] / g[2]) > .02 and g[4]]; print('wrong form:', bad)
    if '-n' in sys.argv: sys.exit(1 if bad else 0)
    with cf.ProcessPoolExecutor(4) as p: print(sum(p.map(one, N, chunksize=8)), 'copies made')
    for n in ('spin-tri', 'spin-blades', 'spin-facet'):
        f = Q/f'menu/gfx/menuqc/{n}.png'; im = Image.open(f)
        for k in (2, 4, 8):
            if not fresh(f.with_name(f'{n}-{k}.png'), f): small(im, im.width // k, im.height // k).save(f.with_name(f'{n}-{k}.png'), optimize=True)
    qc(); t = {k: sum(x.stat().st_size for x in (R/k).rglob('*') if x.is_file()) / 1e6 for k in ('2', '4', '8', '16', 'n')}; print({k: round(v, 1) for k, v in t.items()}, 'MB')
