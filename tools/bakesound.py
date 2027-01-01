#!/usr/bin/env python3
"""bakesound.py: the menu's two loops made for an engine that can't fade a sound that's playing.
A menu starts a sound at a loudness and can put another in its place, no more. So each loop has its way in baked
(the loop itself as it was, sample for sample), and its way out as short pieces cut round the loop: the one nearest
where it's come to takes its place. The curves are the original's (equal power: a sine).
ezQuake mixes a stereo file down to one channel, some of them quieter for it: that's made up for in the table.
Also prints the table of the sounds' lengths for menu/src/ui.qc (SND_TAB)."""
import struct, sys, wave, glob, os
import numpy as np
S = os.path.expanduser('~/qwl-menuqc/run/art/sound/qwl/'); RATE = 44100
def read(n):
    w = wave.open(S + n + '.wav'); assert w.getframerate() == RATE and w.getsampwidth() == 2
    return np.frombuffer(w.readframes(w.getnframes()), '<i2').reshape(-1, w.getnchannels()).astype(float)
def write(n, a, loop=None):      # (loop: where it goes on from at its end)
    ch = a.shape[1]; d = np.clip(np.round(a), -32768, 32767).astype('<i2').tobytes()
    b = b'fmt ' + struct.pack('<IHHIIHH', 16, 1, ch, RATE, RATE * 2 * ch, 2 * ch, 16) + b'data' + struct.pack('<I', len(d)) + d
    if loop is not None: b += b'cue ' + struct.pack('<IIII4sIII', 28, 1, 0, 0, b'data', 0, 0, loop)
    open(S + n + '.wav', 'wb').write(b'RIFF' + struct.pack('<I', 4 + len(b)) + b'WAVE' + b)
def mono(a, name=''):      # both sides in one, its loudness each side's was (never past full scale)
    if a.shape[1] == 1: return a
    m = a.mean(1, keepdims=True); k = min(np.sqrt((a ** 2).mean() / max(1e-9, (m ** 2).mean())), 32767 / np.abs(m).max()); name and print(f'{name}: x{k:.2f}'); return m * k
up = lambda n: np.sin(np.linspace(0, np.pi / 2, n))[:, None]
def loop(n, start, secs_in, secs_out, pieces):      # start: where its loop begins
    a = mono(read(n), n); k = int(secs_in * RATE); o = int(secs_out * RATE)
    if start == 0: b = np.concatenate([a, a[:k]]); at = k      # round once and on past its beginning: the way in is heard once
    else: b = a.copy(); at = start
    b[:k] *= up(k); write(n + '_in', b, at)
    for i in range(pieces):
        f = int(i * len(a) / pieces); c = np.concatenate([a, a[start:]])[f:f + o]; write(f'{n}_out_{i}', c * up(o)[::-1])
    print(n, 'loops', round((len(b) - at) / RATE, 3), 's, all', round(len(b) / RATE, 3))
loop('ambience', 0, 1.5, 0.6, 8); loop('vote_bed', 260210, 1.5, 2.1, 6)
GAIN = dict(queue=4, vote_hit=2, reveal=2.6, reveal_last=3.6, enter=2, intro=2, victory=2, defeat=2, sting_bass=2, potg=2, rankup_rise=2, rankup=2, splash_rise=2, splash_hit=2, series_up=2.6, start_1=2, start_2=2, start_3=2, braam=2)
KINDS = 'splash_rise splash_hit hover tick confirm back notify whoosh clock rise reveal reveal_last queue voice_vote vote_hit ready enter intro vs_bass victory defeat sting_bass potg rankup_rise rankup dm series_up start_1 start_2 start_3 braam'.split()
def lost(a): return np.sqrt((a ** 2).mean() / (a.mean(1) ** 2).mean())      # how much quieter the two sides are as one
def row(k): a = read(k); return f'|{k}|'.ljust(14) + f'{len(a) / RATE:.2f}'.ljust(5) + f'{GAIN.get(k, 0) and round(GAIN[k] * lost(a), 1):g}'.ljust(4)
t = ''.join(map(row, KINDS)); assert len(t) == 23 * len(KINDS)
print(f'const float SNDS = {len(KINDS)};\nstring snd_tab = "{t}";')
