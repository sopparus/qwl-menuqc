"""mocks.py <out.png> <WxH> <"mock line">...: the made-up states, a picture each, two a row."""
import os
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).parent)); from rig import *; from PIL import Image
out, size = sys.argv[1], tuple(map(int, sys.argv[2].split('x'))); L = sys.argv[3:]
c = Client('mocks' + str(os.getpid() % 97), 'http://127.0.0.1:8001', size=size); c.wait(4.5); ims = []
for k, l in enumerate(L):
    for x in l.split(';'): c.cmd(x.strip())
    c.wait(2.2); f = os.path.expanduser(f'~/qwl-menuqc/run/tmp/mock{os.getpid()}-{k}.png'); c.shot(f); ims.append(Image.open(f).convert('RGB').crop((3, 39, 3 + size[0], 39 + size[1]))); os.unlink(f)
print('errors:', c.errors() or 'none'); c.close(); w = min(900, size[0]); h = size[1] * w // size[0]
o = Image.new('RGB', (w * 2, h * ((len(ims) + 1) // 2)))
for k, i in enumerate(ims): o.paste(i.resize((w, h)), ((k % 2) * w, (k // 2) * h))
o.save(out); print(out, o.size)
