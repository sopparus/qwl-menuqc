"""pix.py <page>...: the screenshots dumps.py took of both (SHOT=1), pixel against pixel: how much differs, and where the most (blocks of 40); pix.py <page> x,y,w,h: that part of both and their difference, four times as big -> scratchpad/pix.png"""
import sys, os; import numpy as np; from PIL import Image
D = os.path.expanduser('~/qwl-menuqc/run/dump/'); S = os.path.expanduser('~/qwl-menuqc/run/tmp/')
def two(n): return [np.asarray(Image.open(f'{D}{w}/{n}.png').convert('RGB')).astype(int) for w in 'ov']
a = sys.argv[1:]; B = int(os.environ.get('B', 40)); N = int(os.environ.get('N', 12))
if len(a) == 2 and ',' in a[1]:
    x, y, w, h = map(int, a[1].split(',')); o, v = [i[y:y+h, x:x+w] for i in two(a[0])]; k = max(1, min(8, 1500 // w)); L = [o, v, np.clip(np.abs(o - v) * 3, 0, 255)]
    out = np.concatenate([np.pad(i, ((0, 2), (0, 0), (0, 0)), constant_values=255) for i in L]) if w > h else np.concatenate([np.pad(i, ((0, 0), (0, 2), (0, 0)), constant_values=255) for i in L], 1)
    Image.fromarray(out.astype('u1')).resize((out.shape[1] * k, out.shape[0] * k), Image.NEAREST).save(S + 'pix.png'); print('pix.png', k, 'times; top/left original, then ours, then the difference x3')
else:
    for n in a:
        try: o, v = two(n)
        except OSError as e: print(n, e); continue
        d = np.abs(o - v).max(2); print(f'== {n}: mean {d.mean():.2f}, above 24: {(d > 24).mean() * 100:.2f} %')
        h, w = d.shape; b = d[:h // B * B, :w // B * B].reshape(h // B, B, w // B, B).mean((1, 3)); i = np.argsort(-b.ravel())[:N]
        print('   ', '  '.join(f'{j % (w // B) * B},{j // (w // B) * B}:{b.ravel()[j]:.0f}' for j in i if b.ravel()[j] > 2))
