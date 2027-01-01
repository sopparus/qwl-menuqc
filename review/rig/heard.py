"""heard.py <port> <step>...: what's heard in both clients (SDL's disk driver: written to a file, nothing played), told the same at the same moment.
A step (the first part @<status>: a match told by the brain): <name>|<the original's lines, + between>|<ours>|<secs>. Prints both loudnesses (dB of full scale, every STEP secs) from each step's start; the sound itself in run/heard/<name>-{o,v}.wav"""
import os, sys, wave; os.environ.setdefault('SIZE', '640x360'); os.environ['API'] = 'x'; VOL = os.environ.get('VOL', '0.7'); STEP = float(os.environ.get('STEP', '0.25'))
H = os.path.expanduser('~/qwl-menuqc/run/heard'); os.makedirs(H, exist_ok=True); os.environ['HEAR'] = f'{H}/x{sys.argv[1]}'; os.environ.setdefault('LP', '2')
import numpy as np; import mdump; from mdump import *
if __name__ == '__main__':
    put(None); R = {w: f"{os.environ['HEAR']}-{w}.raw" for w in 'ov'}; [os.path.exists(f) and os.unlink(f) for f in R.values()]; ARGS = ('+s_khz', '44', '+volume', VOL)
    c = Client(f'heard{PORT}', API, size=SZ, env=dict(SDL_AUDIODRIVER='disk', SDL_DISKAUDIOFILE=R['v'], SDL_AUDIO_DISK_OUTPUT_FILE=R['v']), args=(*ARGS, *(['+qwl_nosplash', '0'] if os.environ.get('SPLASH') else []), *os.environ.get('VARGS', '').split())); o = Fork(); marks = []; at = lambda: {w: os.path.getsize(f) if os.path.exists(f) else 0 for w, f in R.items()}
    S = None; time.sleep(13); o.put(f's_khz 44; volume {VOL}'); time.sleep(1.5)
    try:
        for w in sys.argv[2:]:
            n, a, b, s = w.split('|'); marks.append((n, at(), float(s)));
            if a == '@none': put(None); time.sleep(float(s)); S = None; continue
            if a[:1] == '@':      # @<status>[,new][,side=n][,bo=n][,won=1.2]: a match told by the brain, the same to both
                st, *k = a[1:].split(','); kv = dict(x.split('=') for x in k if '=' in x); m = ses(st, int(kv.get('side', 1)), int(kv.get('bo', 3)), new=S is None or 'new' in k, won=tuple(int(x) for x in kv.get('won', '').split('.') if x)); m['id'] = S['id'] if S and 'new' not in k else m['id']; S = m; put(m); time.sleep(float(s)); continue
            T = [threading.Thread(target=lambda: [o.put(l.replace('%', ' ')) for l in a.split('+') if l]), threading.Thread(target=lambda: [c.cmd(l.replace('%', ' ')) for l in b.split('+') if l])]; [x.start() for x in T]; [x.join() for x in T]; time.sleep(float(s))
            for e in c.errors(): print('FAIL', n, e, flush=True)
    finally: o.close(); c.close()
    A = {w: np.fromfile(f, '<i2') for w, f in R.items()}; A = {w: a[:len(a) // 2 * 2].reshape(-1, 2).astype(float) for w, a in A.items()}; db = lambda x: 20 * np.log10(max(1, np.sqrt((x ** 2).mean()) if len(x) else 0) / 32768)
    for n, m, s in marks:
        os.environ.get('ALIGN') or os.environ.get('CUES') or print('==', n)
        for w in 'ov':
            i = m[w] // 4; x = A[w][i:i + int(s * 44100)]; q = int(STEP * 44100); f = wave.open(f'{H}/{n}-{w}.wav', 'wb'); f.setnchannels(2); f.setsampwidth(2); f.setframerate(44100); f.writeframes(x.astype('<i2').tobytes()); f.close()
            if not (os.environ.get('ALIGN') or os.environ.get('CUES')): print('  ', {'o': 'the original', 'v': 'ours      '}[w], ' '.join(f'{db(x[k:k + q]):4.0f}' for k in range(0, max(0, len(x) - q + 1), q)), flush=True)
    if os.environ.get('ALIGN'):      # ALIGN=1: the original later than ours (it asks every eighth second): both from where they fit best
        for n, m, s in marks:
            L = {w: np.array([db(A[w][k:k + 2205]) for k in range(m[w] // 4, min(len(A[w]), m[w] // 4 + int(s * 44100)) - 2205, 2205)]) for w in 'ov'}
            if min(len(L['o']), len(L['v'])) < 60: print('==', n, 'too short'); continue
            def fit(d):
                a, b = (L['o'][d:], L['v']) if d >= 0 else (L['o'], L['v'][-d:]); k = min(len(a), len(b)); return np.corrcoef(a[:k], b[:k])[0, 1] if k >= 40 else -1
            best = max(range(40 - len(L['v']), len(L['o']) - 40), key=fit); a, b = (L['o'][best:], L['v']) if best >= 0 else (L['o'], L['v'][-best:]); q = int(STEP / .05)
            print('==', n, f'(the original {best * .05:+.2f} s against ours, likeness {fit(best):.2f})'); print('   the original', ' '.join(f'{x:4.0f}' for x in a[::q])); print('   ours      ', ' '.join(f'{x:4.0f}' for x in b[::q]))
    [os.unlink(f) for f in R.values()]
    if os.environ.get('CUES'): import cues; [print(f'{n} {s}:', '  '.join(f'{t:.2f} {k} x{g:.2f}' for t, k, g in cues.apart(cues.read(f'{H}/{n}-{w}.wav'))) or '-', flush=True) for n, _, _ in marks for w, s in (('o', 'the original'), ('v', 'ours      '))]      # CUES=1: which sounds (cues.py)
