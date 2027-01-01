"""splashfilm.py <port> [secs from the lock…]: the opening in both clients, filmed and laid on each other at the lock's flash (the original's above, ours below) -> scratchpad/splash.png; the logo's size and light at each. GO="<the original's command>|<ours>": that one instead"""
import os, sys; os.environ.setdefault('SIZE', '960x540'); os.environ['API'] = 'x'
import mdump, shutil; from mdump import *
import numpy as np; from PIL import Image
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); AT = [float(x) for x in sys.argv[2:]] or [-0.9, -0.6, -0.35, -0.15, 0.03, 0.1, 0.3, 0.6, 1.0, 2.0, 3.2]; W, H = SZ; FPS = 30; GO = os.environ.get('GO', 'qwl_splash|qwl_mock splash').split('|')
if __name__ == '__main__':
    put(None); c = Client(f'spl{PORT}', API, size=SZ); o = Fork(); time.sleep(12); o.put('qwl_tab play'); c.cmd('qwl_go play', 'qwl_nosplash 0'); time.sleep(3)
    try:
        for go, env, w in ((lambda: o.put(GO[0]), o.e, 'o'), (lambda: c.cmd(GO[1]), c.env, 'v')):
            go(); time.sleep(7); d = pathlib.Path(S + 'spl-' + w); shutil.rmtree(d, ignore_errors=True); d.mkdir()      # (once first: its pictures read)
            p = subprocess.Popen(['ffmpeg', '-loglevel', 'error', '-f', 'x11grab', '-framerate', str(FPS), '-video_size', f'{W}x{H}', '-i', env['DISPLAY'] + '+3,39', '-t', os.environ.get('SECS', '6.5'), str(d/'%04d.png')], env=env); time.sleep(.7); go(); p.wait()
        print(c.errors())
    finally: o.close(); c.close()
    F = {}; L = {}
    for w in 'ov':
        F[w] = [np.asarray(Image.open(f).convert('RGB')).astype(int) for f in sorted(pathlib.Path(S + 'spl-' + w).glob('*.png'))]; k = [f[20:60, 20:60].mean() for f in F[w]]; L[w] = int(np.argmax(k)); print(w, len(F[w]), 'frames, the flash at', L[w], round(max(k), 1))
    rows = []
    for w in 'ov':
        r = []
        for t in AT:
            f = F[w][min(len(F[w]) - 1, max(0, L[w] + round(t * len(F[w]) / float(os.environ.get('SECS', '6.5')))))]; m = f.max(2) > 90; ys, xs = np.nonzero(m[:int(H * .72)]); r.append(f.astype('uint8'))
            print(w, f'{t:5.2f}', 'x', (xs.min(), xs.max()) if len(xs) else '-', 'y', (ys.min(), ys.max()) if len(ys) else '-', 'light', round(float(f[:int(H*.72)][m[:int(H*.72)]].mean()), 1) if len(xs) else 0, 'n', len(xs))
        rows.append(np.hstack(r))
    Image.fromarray(np.vstack(rows)).resize((min(2600, 300 * len(AT)), int(min(2600, 300 * len(AT)) / len(AT) * H / W * 2))).save(S + 'splash.png')
