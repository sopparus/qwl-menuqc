"""streams.py: the website's animated covers and frames (AVIF, which a stock ezQuake can't read) as sheets of cells: gfx/qwl/anim/<name>.jpg (covers)
and .png (frames, 256 colours with their alpha), and menu/src/gen3.qc, their list: name|cells|cols|seconds."""
import json, pathlib, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
Q = pathlib.Path.home()/'qwl-menuqc'; S = Q/'run/art/gfx/qwl/stream'; O = Q/'run/art/gfx/qwl/anim'; O.mkdir(exist_ok=True)
HAVE = {l.strip().strip('",').split('|')[0]: l.strip().strip('",') for l in (Q/'menu/src/gen3.qc').read_text().split('\n') if '|' in l and l.startswith('"')}
def one(f):
    if not sys.argv[1:] and f.stem in HAVE and any((O/(f.stem+e)).exists() for e in ('.jpg', '.png')): return HAVE[f.stem]      # made before (named: made anew)
    cover = f.stem.startswith('cover'); q = lambda *a: subprocess.run(a, check=True, capture_output=True, stdin=subprocess.DEVNULL).stdout      # (ffmpeg's: Pillow can't always read AVIF)
    ss = [s for s in json.loads(q('ffprobe', '-v', 'error', '-show_streams', '-of', 'json', f))['streams'] if int(s.get('nb_frames', 1)) > 1]; n = int(ss[0]['nb_frames']); secs = float(ss[0]['duration'])
    cols = 8; k = 48 if cover else min(64, max(24, round(secs * 14) // 8 * 8)); w, h = (240, 324) if cover else (160, 160)
    sh = Image.new('RGB' if cover else 'RGBA', (cols*w, -(-k//cols)*h)); want = {round(i*n/k): i for i in range(k)}
    pick = '+'.join(f'eq(n,{i})' for i in want); g = f"[0:{ss[0]['index']}]format=rgb24" + ('' if cover else f"[c];[0:{ss[1]['index']}]format=gray[a];[c][a]alphamerge") + f",select='{pick}',format={'rgb24' if cover else 'rgba'}"
    W, H = ss[0]['width'], ss[0]['height']; raw = q('ffmpeg', '-v', 'error', '-i', f, '-filter_complex', g, '-fps_mode', 'passthrough', '-f', 'rawvideo', '-'); z = W*H*len(sh.mode); assert len(raw) == z*k, (f.stem, len(raw) / z, k)
    for i in range(k): sh.paste(Image.frombytes(sh.mode, (W, H), raw[i*z:(i+1)*z]).resize((w, h), Image.LANCZOS), (i % cols*w, i//cols*h))
    if cover: sh.save(O/(f.stem+'.jpg'), quality=80, subsampling=0)
    else: sh.quantize(255, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG).save(O/(f.stem+'.png'), optimize=True)
    return f'{f.stem}|{k}|{cols}|{secs:.2f}'
if __name__ == '__main__':
    fs = sorted(S.glob('*.avif')); fs = [f for f in fs if not sys.argv[1:] or f.stem in sys.argv[1:]]
    with ProcessPoolExecutor(5) as p: L = list(p.map(one, fs))
    if not sys.argv[1:]: (Q/'menu/src/gen3.qc').write_text('// made by tools/streams.py: the animated covers and frames: name|cells|cols|seconds\nconst float ANIMS = %d;\nstring an_list[%d] = {\n%s\n};\n' % (len(L), len(L), ',\n'.join('"%s"' % x for x in L)))
    print(len(L), L[:2])
