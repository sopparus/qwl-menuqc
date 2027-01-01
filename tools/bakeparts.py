#!/usr/bin/env python3
# bakeparts.py: the helmets' own pictures (hero_parts_*) -> art/gfx/qwl/hero/part-*.png, 6 x 4 turns
import numpy as np,os
from PIL import Image
Q=os.path.expanduser('~/qwl-menuqc')
for h in('combat','viking','hairpiece'):
    k,w=[np.asarray(Image.open(f'{Q}/run/shots/hero/hero_parts_{h}_{c}.png').convert('RGB')).astype(np.float32)[:800,:1200]/255 for c in 'kw']
    a=np.clip(1-(w-k).mean(2),0,1); c=np.where(a[...,None]>.004,k/np.maximum(a[...,None],.004),0)
    I=Image.fromarray((np.clip(np.dstack([c,a]),0,1)*255+.5).astype(np.uint8)).resize((768,512),Image.LANCZOS); I.save(f'{Q}/run/art/gfx/qwl/hero/part-{h}.png'); print(h,a.max())
