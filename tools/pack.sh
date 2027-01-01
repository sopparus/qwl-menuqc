#!/usr/bin/env bash
# pack.sh: the menu as one file, run/dist/qwl.pk3 (menu.dat, its preview module and all its art), to drop in a Quake folder's qw/
python3 ~/qwl-menuqc/tools/lod.py || exit 1      # (the small copies of what's new or changed)
cd ~/qwl-menuqc/run/base-menu/qw; mkdir -p ../../dist; out=$(realpath ../../dist)/qwl.pk3; tmp=$out.tmp.zip
python3 - "$tmp" <<'P'
import sys, os, zipfile, concurrent.futures as cf
z = zipfile.ZipFile(sys.argv[1], 'w', zipfile.ZIP_DEFLATED, compresslevel=6); n = 0
for top in ('menu.dat', 'qwlpreview.dat', 'gfx', 'progs', 'sound', 'textures'):
    fs = [top] if os.path.isfile(top) else sorted(os.path.join(d, f) for d, _, g in os.walk(top, followlinks=True) for f in g)
    fs = [f for f in fs if not any(x in f for x in ('qwl/stream/', 'qwl/vfx-', 'qwl/hexlive', 'qwl/hexhero', 'qwl/hexframe', 'qwl/edgelive-us', 'qwl/edgelive-them', 'gfx/qwl/edgelive-white', 'qwl/_logo', 'qwl/baked', 'textures/charsets/', '.lno', 'built.from'))]      # (what the menu never draws)
    fs = [f for f in fs if not (f.startswith('sound/qwl/') and (f[10:-4] in ('ambience', 'vote_bed', 'vs', 'voice_join', 'voice_leave') or f[10:-4] == 'orb_burst' or f[10:12] in ('m/', 'p/')))]      # (nor plays: its loops have their own copies, tools/bakesound.py; the orb's other three are KTX's to play)
    for f in fs: z.write(f, compress_type=zipfile.ZIP_STORED if f.endswith(('.png', '.jpg', '.ogg')) else None); n += 1
z.close(); print(n, 'files')
P
mv "$tmp" "$out"; ls -la "$out" | awk '{print $5/1e6" MB", $9}'
