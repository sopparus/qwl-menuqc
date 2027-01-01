"""logomdl.py: the fork's intro logo (an md3) as the MDLs ezQuake's menu scenes draw: qwlogo1.mdl its flight (frames 0-63), qwlogo2.mdl
the lock (64-78) in a box of its own, finer. Two skins each: its colours, pale steel (skins as pngs beside them too)."""
import struct, re, numpy as np
from PIL import Image
from pathlib import Path
Q = Path.home()/'qwl-menuqc'; S = Q/'fork/assets/qwleague/progs/intro'; out = Q/'run/base-menu/qw/progs'
b = (S/'qwl-logo.md3').read_bytes(); o = 4532; nf, nv, nt, ot, osh, ost, ox = 79, 390, 316, 176, 108, 3968, 7088
nv, nt, ot, osh, ost, ox = struct.unpack('<6i', b[o+80:o+104])
raw = np.frombuffer(b, '<i2', nf*nv*4, o+ox).reshape(nf, nv, 4); V = raw[:, :, :3]/64.; pack = raw[:, :, 3].astype(int) & 0xffff
la, lo = (pack >> 8 & 255)*np.pi/128, (pack & 255)*np.pi/128
N = np.stack([np.cos(la)*np.sin(lo), np.sin(la)*np.sin(lo), np.cos(lo)], -1)
T = np.frombuffer(b, '<i4', nt*3, o+ot).reshape(nt, 3); ST = np.frombuffer(b, '<f4', nv*2, o+ost).reshape(nv, 2)
A = np.array([[float(x) for x in m] for m in re.findall(r'\{\s*(-?[\d.]+)f?,\s*(-?[\d.]+)f?,\s*(-?[\d.]+)f?\s*\}', (Q/'ezquake/src/anorms.h').read_text())]); assert len(A) == 162
pal = np.frombuffer((Q/'ezquake/src').joinpath('palette.lmp').read_bytes(), 'u1').reshape(256, 3).astype(int) if (Q/'ezquake/src/palette.lmp').exists() else None
if pal is None:
    p = (Q/'run/base-menu/id1/pak0.pak').read_bytes(); d, l = struct.unpack('<2i', p[4:12])
    for i in range(l//64):
        n, at, ln = struct.unpack('<56s2i', p[d+i*64:d+i*64+64])
        if n.split(b'\0')[0] == b'gfx/palette.lmp': pal = np.frombuffer(p[at:at+768], 'u1').reshape(256, 3).astype(int)
W, H = 256, 512
def skin(im):
    a = np.asarray(im.convert('RGB').resize((W, H))).reshape(-1, 3).astype(int); u, inv = np.unique(a, axis=0, return_inverse=True)
    return np.array([((pal[:224]-c)**2).sum(1).argmin() for c in u], 'u1')[inv.ravel()].tobytes()
tex = Q/'run/base-menu/qw/textures/models'; tex.mkdir(parents=True, exist_ok=True)
def lit(im):      # the fork's shader leaves the bright and the strong colours lit (its `glow`), the sides in its studio's light: those as much darker here as the menu's light on the logo is stronger than on the steel
    a = np.asarray(im).astype(float)/255; v, mi = a.max(2), a.min(2); st = lambda lo, hi, x: (lambda u: u*u*(3-2*u))(np.clip((x-lo)/(hi-lo), 0, 1))
    g = np.maximum(st(.3, .6, (v-mi)*v), st(.7, .95, v)); return Image.fromarray((a*(g+(1-g)*1.05/1.79)[..., None]*255+.5).astype('u1'))
ims = [lit(Image.open(S/'qwl-logo.png').convert('RGB')), Image.open(S/'qwl-logo_pale.png').convert('RGB').resize((W, H))]; skins = [skin(i) for i in ims]
for name, a, z in (('qwlogo1', 0, 64), ('qwlogo2', 64, 79)):
    v = V[a:z]; lo_, hi = v.min((0, 1)), v.max((0, 1)); sc = (hi-lo_)/255; r = float(np.linalg.norm(np.maximum(abs(lo_), abs(hi))))
    f = struct.pack('<4si3f3ff3f8if', b'IDPO', 6, *sc, *lo_, r, 0, 0, 0, 2, W, H, nv, nt, z-a, 0, 0, 10.0)
    for s in skins: f += struct.pack('<i', 0)+s
    for s, t in ST: f += struct.pack('<3i', 0, int(np.clip(s*W, 0, W-1)), int(np.clip(t*H, 0, H-1)))
    for t in T: f += struct.pack('<4i', 1, *map(int, t))
    for k in range(a, z):
        q = np.clip(np.round((V[k]-lo_)/sc), 0, 255).astype('u1'); n = (N[k] @ A.T).argmax(1)
        f += struct.pack('<i4B4B16s', 0, *q.min(0), 0, *q.max(0), 0, b'f%d' % k)+np.c_[q, n.astype('u1')].tobytes()
    (out/f'{name}.mdl').write_bytes(f)
    for i, im in enumerate(ims): im.save(tex/f'{name}_{i}.png')
    print(name, len(f), sc)
