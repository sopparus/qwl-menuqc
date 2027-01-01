"""streams.py: the website's animated covers and frames (AVIF, which a stock ezQuake can't read) as sheets of cells: gfx/qwl/anim/<name>.jpg (covers)
and .png (frames, 256 colours with their alpha), and menu/src/gen3.qc, their list: name|cells|cols|seconds."""
import pathlib, sys
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
Q = pathlib.Path.home()/'qwl-menuqc'; S = Q/'run/art/gfx/qwl/stream'; O = Q/'run/art/gfx/qwl/anim'; O.mkdir(exist_ok=True)
def one(f):
    im = Image.open(f); cover = f.stem.startswith('cover'); n = im.n_frames; im.seek(0); im.load(); secs = n * (im.info.get('duration') or 42) / 1000
    cols = 8; k = 48 if cover else min(64, max(24, round(secs * 14) // 8 * 8)); w, h = (240, 324) if cover else (160, 160)
    sh = Image.new('RGB' if cover else 'RGBA', (cols*w, -(-k//cols)*h)); want = {round(i*n/k): i for i in range(k)}
    for j in range(n):
        if j in want:
            im.seek(j); c = im.convert(sh.mode).resize((w, h), Image.LANCZOS); i = want[j]; sh.paste(c, (i % cols*w, i//cols*h))
    if cover: sh.save(O/(f.stem+'.jpg'), quality=80, subsampling=0)
    else: sh.quantize(255, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG).save(O/(f.stem+'.png'), optimize=True)
    return f'{f.stem}|{k}|{cols}|{secs:.2f}'
if __name__ == '__main__':
    fs = sorted(S.glob('*.avif')); fs = [f for f in fs if not sys.argv[1:] or f.stem in sys.argv[1:]]
    with ProcessPoolExecutor(5) as p: L = list(p.map(one, fs))
    if not sys.argv[1:]: (Q/'menu/src/gen3.qc').write_text('// made by tools/streams.py: the animated covers and frames: name|cells|cols|seconds\nconst float ANIMS = %d;\nstring an_list[%d] = {\n%s\n};\n' % (len(L), len(L), ',\n'.join('"%s"' % x for x in L)))
    print(len(L), L[:2])
