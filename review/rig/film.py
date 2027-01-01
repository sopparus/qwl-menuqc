"""film.py <map no> <sec,sec,…> [out]: the original's pictures (above) and ours (below) of a map's end, those nearest to each second, off realgame.py's FILM."""
import os
import sys, pathlib, subprocess
S = pathlib.Path(os.path.expanduser('~/qwl-menuqc/run/tmp')); m = sys.argv[1]; at = [float(x) for x in sys.argv[2].split(',')]; out = S/(sys.argv[3] if len(sys.argv) > 3 else 'film.png'); rows = []
for w in 'ov':
    f = sorted(S.glob(f'film-{w}-{m}-*.png')); t = [float(p.stem.split('-')[-1]) for p in f]; pick = [f[min(range(len(t)), key=lambda i: abs(t[i] - x))] for x in at]; rows += pick; print(w, len(f), 'frames', ' '.join(p.stem.split('-')[-1] for p in pick))
subprocess.run(['montage', *map(str, rows), '-tile', f'{len(at)}x2', '-geometry', f'{max(320, 1920 // len(at))}x+3+3', str(out)])
