"""summary.py <out.png> <WxH> <victory|defeat|rankup> <n a side> <seconds>...: the series' end at those moments."""
import os
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).parent)); from rig import *; from PIL import Image
out, size, what, n = sys.argv[1], tuple(map(int, sys.argv[2].split('x'))), sys.argv[3], sys.argv[4]; T = list(map(float, sys.argv[5:]))
c = Client('summ' + str(os.getpid() % 97), 'http://127.0.0.1:8001', size=size); c.wait(4.5); c.cmd(f'qwl_mock {what} {n}'); c.wait(.3); ims = []
end = time.time() + 14
while c.g('af_ph') not in ('2', '2.0') and time.time() < end: c.key('Return'); c.wait(.25)
print('ph', c.g('af_ph')); t0 = time.time() - (float(c.g('ui_t')) - float(c.g('af_t0')))
for k, t in enumerate(T):
    c.wait(max(0, t0 + t - time.time())); f = os.path.expanduser(f'~/qwl-menuqc/run/tmp/sum{os.getpid()}-{k}.png'); c.shot(f); ims.append(Image.open(f).convert('RGB').crop((3, 39, 3 + size[0], 39 + size[1]))); os.unlink(f); print(t, 'at', round(float(c.g('ui_t')) - float(c.g('af_t0')), 2))
print('errors:', c.errors() or 'none'); c.close(); w = min(900, size[0]); h = size[1] * w // size[0]
o = Image.new('RGB', (w * min(2, len(ims)), h * ((len(ims) + 1) // 2)))
for k, i in enumerate(ims): o.paste(i.resize((w, h)), ((k % 2) * w, (k // 2) * h))
o.save(out); print(out, o.size)
