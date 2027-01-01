#!/usr/bin/env bash
# trace.sh <log>...: the menu's stack at its error, by name (from a client run with ENG=ezquake-dbg)
cd ~/qwl-menuqc; python3 - "$@" <<'P'
import struct,sys,os,re
d=open('menu/menu.dat','rb').read()
v,crc,os_,ns,og,ng,ofl,nf,of,nfn,ost,nst,oglob,nglob=struct.unpack('<14i',d[:56])
def name(i):
    n=struct.unpack('<i',d[of+i*36+16:of+i*36+20])[0]; return d[ost+n:d.index(b'\0',ost+n)].decode('latin1')
for f in sys.argv[1:]:
    t=open(f,errors='replace').read(); i=t.find('MENUQC ERROR')
    if i<0: print(f.split('/')[-1],'no error'); continue
    print(f.split('/')[-1], t[i:].split('\n')[0], ' < '.join(name(int(x)) for x in re.findall(r'  FN (\d+)',t[i:])[:8]))
P
