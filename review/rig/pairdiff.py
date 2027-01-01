"""pairdiff.py <name>…: where run/pairs/<name>-o.png and -v.png differ: the picture in cells of 24, each cell's mean difference after a slight blur; neighbouring cells over the limit joined, the biggest listed, and their cut-outs (theirs left, ours right) in scratchpad/pd-<name>.png"""
import sys, os; from PIL import Image, ImageFilter, ImageDraw; import numpy as np
Q = os.path.expanduser('~/qwl-menuqc/run/pairs/'); S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); C = 24; LIM = float(os.environ.get('LIM', '7')); MOST = int(os.environ.get('MOST', '9'))
for n in sys.argv[1:]:
    a, b = (Image.open(Q + n + s).convert('RGB') for s in ('-o.png', '-v.png')); f = lambda i: np.asarray(i.filter(ImageFilter.GaussianBlur(2.2))).astype(float); d = np.abs(f(a) - f(b)).max(2)
    h, w = (d.shape[0] // C, d.shape[1] // C); g = d[:h * C, :w * C].reshape(h, C, w, C).mean((1, 3)); on = g > LIM; seen = np.zeros_like(on); R = []
    for y in range(h):
        for x in range(w):
            if not on[y, x] or seen[y, x]: continue
            q = [(y, x)]; seen[y, x] = 1; c = []
            while q:
                j, i = q.pop(); c.append((j, i))
                for jj in range(j - 1, j + 2):
                    for ii in range(i - 1, i + 2):
                        if 0 <= jj < h and 0 <= ii < w and on[jj, ii] and not seen[jj, ii]: seen[jj, ii] = 1; q.append((jj, ii))
            ys, xs = zip(*c); R.append((sum(g[p] for p in c), min(xs) * C, min(ys) * C, (max(xs) + 1) * C, (max(ys) + 1) * C))
    R.sort(reverse=True); print(n, len(R), 'places:', [(round(s), box) for s, *box in R[:MOST]])
    rows = []; W = 1500
    for s, x0, y0, x1, y1 in R[:MOST]:
        x0, y0, x1, y1 = max(0, x0 - 14), max(0, y0 - 14), min(a.width, x1 + 14), min(a.height, y1 + 14); k = min(3, (W - 10) / 2 / (x1 - x0), 420 / (y1 - y0)); z = (max(1, int((x1 - x0) * k)), max(1, int((y1 - y0) * k))); r = Image.new('RGB', (W, z[1] + 20), (60, 0, 60))
        r.paste(a.crop((x0, y0, x1, y1)).resize(z), (0, 18)); r.paste(b.crop((x0, y0, x1, y1)).resize(z), (W // 2 + 5, 18)); ImageDraw.Draw(r).text((4, 3), f'{x0},{y0} - {x1},{y1}   {s:.0f}', (255, 255, 0)); rows.append(r)
    o = Image.new('RGB', (W, max(1, sum(r.height for r in rows))), (0, 0, 0)); y = 0
    for r in rows: o.paste(r, (0, y)); y += r.height
    o.save(S + f'pd-{n}.png')
