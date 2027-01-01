#!/usr/bin/env python3
# bakepack.py: run/shots/hero/*.png (tools/bake.sh) -> the menu's pictures of the warrior, art/gfx/qwl/hero/
import numpy as np, sys, os
from PIL import Image
Q=os.path.expanduser('~/qwl-menuqc'); S=Q+'/run/shots/hero/'; O=Q+'/run/art/gfx/qwl/hero/'; os.makedirs(O,exist_ok=True)
ACC=np.array([1,.227,.129])
def strip(h,n,p): return np.asarray(Image.open(f'{S}hero_helmet-{h}_{n:02d}_{p}.png').convert('RGB')).astype(np.float32)/255
def cells(h,a,b):                                   # frames a..b: premultiplied colour, alpha, the rim light alone
    out=[];cache={}
    for c in range(a,b):
        n,i=divmod(c,5)
        if n not in cache: cache={n:[strip(h,n,p) for p in 'kwl']}
        k,w,l=[x[220:880,10+320*i:310+320*i] for x in cache[n]]
        al=np.clip(1-(w-k).mean(2),0,1); out.append((k,al,np.clip(l-k,0,1)))
    return out
def save(name,rows,cols,cs,add=False):
    h,w=cs[0][0].shape[:2]; im=np.zeros((rows*h,cols*w,4),np.float32)
    for i,(c,a) in enumerate(cs):
        y,x=divmod(i,cols); y*=h;x*=w
        rgb=np.where(a[...,None]>.004,c/np.maximum(a[...,None],.004),0) if not add else c
        im[y:y+h,x:x+w,:3]=np.clip(rgb,0,1); im[y:y+h,x:x+w,3]=1 if add else a
    if not add:                                     # bleed colour a little past the edge, for the filter
        from PIL import ImageFilter
        base=Image.fromarray((im[...,:3]*im[...,3:]*255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3)); al=Image.fromarray((im[...,3]*255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3))
        b=np.asarray(base)/255.; al=np.asarray(al)[...,None]/255.; f=np.where(al>0,b/np.maximum(al,1/255),0); m=im[...,3:]<.02; im[...,:3]=np.where(m,np.clip(f,0,1),im[...,:3])
    I=Image.fromarray((im*255+.5).astype(np.uint8)); I=I.convert('RGB') if add else I; I.save(O+name+'.png'); print(name,I.size,os.path.getsize(O+name+'.png')>>10,'kB')
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
Y,X=np.mgrid[220:880,-150:150].astype(np.float32); NECK=349
body_m=ss(Y,NECK-12,NECK-7)*1.0; side=ss(np.abs(X),46,52)*(ss(Y,318,324)); body_m=np.maximum(body_m,side)
head_m=(1-ss(Y,NECK-4,NECK+4))*(1-np.maximum(0,ss(np.abs(X),46,54)*ss(Y,316,324)))
hs=sys.argv[1:] or ['combat','viking','hairpiece']
if 'combat' in hs:
    b=cells('combat',0,8)
    ref=b[0][0].mean(2)[20:110,90:210]              # how the head rides on the breath
    for i in (3,7):
        best=min((np.abs(np.roll(b[i][0].mean(2),(-dy,-dx),(0,1))[20:110,90:210]-ref).sum(),dy,dx) for dy in range(-8,9) for dx in range(-4,5)); print('breath',i,'head moves',best[1:])
    save('body',2,4,[(k*body_m[...,None],a*body_m) for k,a,l in b]); save('body-rim',2,4,[(l*body_m[...,None],a) for k,a,l in b],True)
for h in hs:
    c=cells(h,8,93); H=slice(20,148),slice(86,214)
    save('head-'+h,5,17,[((k*head_m[...,None])[H],(a*head_m)[H]) for k,a,l in c]); save('head-'+h+'-rim',5,17,[((l*head_m[...,None])[H],a[H]) for k,a,l in c],True)
    save('turn-'+h,4,12,[(np.clip(k+l*ACC,0,1),np.maximum(a,(l*ACC).max(2)*(a>.02))) for k,a,l in cells(h,93,141)])
