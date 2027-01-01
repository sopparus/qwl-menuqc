"""cues.py <name>...: which of the league's sounds are heard in run/heard/<name>-{o,v}.wav (heard.py), when and how loud: the recordings taken apart, the one that explains most first.
Prints: seconds from the step's start, the sound, its loudness against its file (volume and gain in it); loops in pieces of 3 s (their place in the loop after the @)"""
import sys, os, wave, glob, numpy as np
S = os.path.expanduser('~/qwl-menuqc/run/art/sound/qwl/'); H = os.path.expanduser('~/qwl-menuqc/run/heard/'); DEC = 4; R = 44100 // DEC; LEAST = float(os.environ.get('LEAST', '0.03'))
def read(f):
    w = wave.open(f); a = np.frombuffer(w.readframes(w.getnframes()), '<i2').reshape(-1, w.getnchannels()).astype(float).mean(1); a = a[:len(a) // DEC * DEC].reshape(-1, DEC).mean(1); return a - a.mean()
T = {}
for f in sorted(glob.glob(S + '*.wav')) + (sorted(glob.glob(S + 'map/*.wav')) if os.environ.get('MAPS') else []):
    n = f[len(S):-4]
    if '_in' in n or '_out' in n: continue
    a = read(f)
    if n in ('ambience', 'vote_bed'): T.update({f'{n}@{k // R}': a[k:k + 3 * R] for k in range(0, len(a) - 3 * R, 3 * R)})
    else: T[n] = a
def apart(x, most=40):
    N = 1 << int(np.ceil(np.log2(len(x) + max(len(t) for t in T.values())))); F = {n: np.conj(np.fft.rfft(t, N)) for n, t in T.items()}; E = {n: (t ** 2).sum() for n, t in T.items()}; out = []; x = x.copy(); full = (x ** 2).sum()
    for _ in range(most):
        X = np.fft.rfft(x, N); best = (0,)
        for n in T:
            c = np.fft.irfft(X * F[n], N)[:len(x)]; k = int(np.argmax(np.abs(c))); m = min(len(T[n]), len(x) - k)
            if m < 0.08 * R: continue
            e = (T[n][:m] ** 2).sum(); g = c[k] / max(e, 1e-9); gain = c[k] ** 2 / max(e, 1e-9); norm = gain / max(1e-9, (x[k:k + m] ** 2).sum())      # (how much of what's there it explains)
            if g > LEAST and norm > 0.12 and gain > best[0]: best = (gain, n, k, g, m)
        if not best[0]: break
        _, n, k, g, m = best; x[k:k + m] -= g * T[n][:m]; out.append((k / R, n, g))
        if (x ** 2).sum() < 1e-4 * full: break
    return sorted(out)
if __name__ == '__main__':
    for n in sys.argv[1:]:
        for w, s in (('o', 'the original'), ('v', 'ours')):
            L = apart(read(f'{H}{n}-{w}.wav')); print(f'{n} {s}:', '  '.join(f'{t:.2f} {k} x{g:.2f}' for t, k, g in L) or '-', flush=True)
