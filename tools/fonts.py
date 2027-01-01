"""fonts.py: the menu's letters, each size from 11 to 40 pixels as itself and above it the client's ladder by 10 %, rasterised as it does it
(font/bakefont.c): gfx/qwl/f/b<px>.png the body's, d<px>.png the display's. ui.qc's TextAt knows the cells by the same sums."""
import subprocess, os; from math import ceil; import numpy as np; from PIL import Image
Q = os.path.expanduser('~/qwl-menuqc/'); T = {'b': ('IBMPlexSans-Medium.ttf', 0.93, 59), 'd': ('SairaCondensed-ExtraBold.ttf', 0.78, 152)}; O = Q + 'run/art/gfx/qwl/f/'
R = list(range(11, 41)); r = 40.0
while r < 138.5: r *= 1.1; R.append(ceil(r - .01))
os.makedirs(O, exist_ok=True); t = 0
for k, (f, w, top) in T.items():
    for px in [x for x in R if x <= top]:
        ox = 2 + px // 50; g = (ceil(px * w) + 3 + px // 50, ceil(px * 1.02) + 4, ox, ceil(px * .8) + 2)
        p = subprocess.run([Q + 'tools/font/bakefont', Q + 'fork/tools/fonts/' + f, str(px), *map(str, g)], capture_output=True); assert p.returncode == 0, (k, px, g, p.returncode)
        a = np.frombuffer(p.stdout, 'u1').reshape(g[1] * 6, g[0] * 16); i = np.full((*a.shape, 4), 255, 'u1'); i[..., 3] = a; n = f'{O}{k}{px}.png'; Image.fromarray(i).save(n, optimize=True); t += os.path.getsize(n)
print(R, f'{t / 1e6:.1f} MB')
