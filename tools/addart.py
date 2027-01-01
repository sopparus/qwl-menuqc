"""addart.py: the pictures the menu adds as light, their alpha's square root (gfx/qwl/add/): the engine's additive blend counts alpha twice."""
from PIL import Image; import numpy as np; from pathlib import Path
d = Path.home()/'qwl-menuqc/run/art/gfx/qwl'; (d/'add').mkdir(exist_ok=True); n = []
for pat in 'glow-white mote-diamond mote-master mote-grandmaster glint aura-halo-* aura-rays-* aura-sheen-* fuse-flare ring-soft edge-beam* edge-glare* facet-up facet-down light-band line-fade beam-down beam-up relic-shaft edgelive-white-* glow-line'.split():
    for f in d.glob(pat+'.png'):
        a = np.asarray(Image.open(f).convert('RGBA')).astype(float); a[..., 3] = np.sqrt(a[..., 3]/255)*255
        Image.fromarray(np.round(a).astype('u1')).save(d/'add'/f.name); n.append(f.stem)
print(len(n), ' '.join(sorted(n)))
