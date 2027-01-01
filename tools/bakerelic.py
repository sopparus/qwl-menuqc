#!/usr/bin/env python3
# bakerelic.py <relic>: run/base-fork/qw/relic_<id>_NN_{k,w}.png (QWL_BAKE=relic-<id> tools/shot.sh fork ..., 180 of it two degrees apart, on black and on white) -> run/art/gfx/qwl/relics/<id>-turn.png, 15 x 12
import numpy as np, os, sys
from PIL import Image, ImageFilter
Q=os.path.expanduser('~/qwl-menuqc'); id=sys.argv[1]; S=f'{Q}/run/base-fork/qw/relic_{id}_'; N=180; C=15; CW,CH=320,450
rd=lambda n,p:np.asarray(Image.open(f'{S}{n:02d}_{p}.png').convert('RGB')).astype(np.float32)/255
cells=[]
for n in range(N//5):
    k,w=rd(n,'k'),rd(n,'w'); a=np.clip(1-(w-k).mean(2),0,1)
    for i in range(5):
        s=np.s_[0:CH,i*CW:(i+1)*CW]; cells.append((k[s],a[s]))
ys=[np.where(a.max(1)>.02)[0] for _,a in cells]; xs=[np.where(a.max(0)>.02)[0] for _,a in cells]
if min(map(len,ys))==0: sys.exit('a picture without it: '+str([i for i,y in enumerate(ys) if not len(y)]))
x0,x1,y0,y1=min(x[0] for x in xs),max(x[-1] for x in xs)+1,min(y[0] for y in ys),max(y[-1] for y in ys)+1
r=max(CW/2-x0,x1-CW/2)+2; h0,h1=int(CW/2-np.ceil(r)),int(CW/2+np.ceil(r)); y0=max(0,y0-2); y1=min(CH,y1+1); w,h=h1-h0,y1-y0      # (twelve rows of it under 4096)
print('its middle',CW/2-h0,'of',w,'- its foot',CH*.92-y0,'of',h,'- 330 of it tall')
R=-(-N//C); im=np.zeros((R*h,C*w,4),np.float32)
for i,(k,a) in enumerate(cells):
    y,x=divmod(i,C); k=k[y0:y1,h0:h1]; a=a[y0:y1,h0:h1]; o=im[y*h:(y+1)*h,x*w:(x+1)*w]; o[...,:3]=np.where(a[...,None]>.004,np.clip(k/np.maximum(a[...,None],.004),0,1),0); o[...,3]=a
base=Image.fromarray((im[...,:3]*im[...,3:]*255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3)); al=Image.fromarray((im[...,3]*255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3))      # colour a little past its edge, for the filter
b=np.asarray(base)/255.; al=np.asarray(al)[...,None]/255.; f=np.where(al>0,b/np.maximum(al,1/255),0); m=im[...,3:]<.02; im[...,:3]=np.where(m,np.clip(f,0,1),im[...,:3])
I=Image.fromarray((im*255+.5).astype(np.uint8)); O=f'{Q}/run/art/gfx/qwl/relics/{id}-turn.png'; I.save(O); print(O,I.size,os.path.getsize(O)>>10,'kB')
