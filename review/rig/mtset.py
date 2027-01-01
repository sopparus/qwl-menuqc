"""mtset.py <lane>/<of>: every row of SETTINGS pressed for real and read back in ezQuake: its value before and after, wanted what the row's kind and list say; then all that's changed saved, Quake started anew, and read again -> run/mt/set-<lane>.json"""
import sys, collections; from mt import *
lane, of = map(int, sys.argv[1].split('/')); W_, H_ = 1280, 720; T = MT(lane, size=(W_, H_)); c = T.c
src = (Q/'menu/src/opts.qc').read_text('latin1'); ROW = [m.split('|') for m in re.findall(r'op_row\[\d+\] = "([^"]*)"', src)]; first = [int(x) for x in re.findall(r't == \d\) return (\d+);', src)]
cv = T.cv
AGAIN = sys.argv[2:] == ['again']; OUT = 'setagain' if AGAIN else 'set'; SLOW = .9 if AGAIN else .3
if len(sys.argv) > 2 and not AGAIN: print(cv(*sys.argv[2:]), c.con()[-600:]); T.stop(); sys.exit()
SKIP = {'menu_advanced': 'taken last', 'ruleset': 'on its own (mtset2)', 'vid_renderer': 'on its own', 'cfg_use_home': 'on its own', 'cfg_use_gamedir': 'on its own', 'cfg_save_cvars': 'on its own', 'cfg_save_binds': 'on its own', 'menu_ingame': 'on its own'}
out = []; c.cmd('menu_advanced 1'); c.wait(.3); G = []
for t in range(7):      # the rows as OptLoad has them with everything shown
    g = -1; n = 0
    for r in ROW[first[t]:first[t + 1] if t + 1 < len(first) else len(ROW)]:
        if r[0] == '-': g += 1; continue
        G.append(dict(tab=t, grp=max(g, 0), i=n, k=r[0], lab=r[2], var=r[3], lo=r[4], hi=r[5], step=r[6], x=r[7])); n += 1
if AGAIN: bad = {(o['tab'], o['grp'], o['var'], o['lab']) for f in (Q/'run/mt').glob('set-?.json') for o in json.load(open(f)) if o['res'] != 'ok' and not o['res'].startswith('SKIP')}; G = [r for r in G if (r['tab'], r['grp'], r['var'], r['lab']) in bad]
vs = sorted({(r['tab'], r['grp']) for r in G}); mine = [v for j, v in enumerate(vs) if j % of == lane - 1]; num = lambda s: float(s) if s is not None and re.match(r'^-?[\d.]+$', s) else s; nz = lambda s: num(s) if isinstance(num(s), float) else 0.0
same = lambda a, b: a is not None and b is not None and (a == b or (isinstance(num(a), float) and isinstance(num(b), float) and abs(num(a) - num(b)) < 1e-3))
key = iter(list('bghijklnopuvxyz') * 9)
for t, g in mine:
    T.go(f'settings all {t}.{g}', .9, restart=False)
    for r in [r for r in G if (r['tab'], r['grp']) == (t, g)]:
        o = dict(r); out.append(o)
        if r['var'] in SKIP or r['k'] == 'a': o['res'] = 'SKIP ' + SKIP.get(r['var'], 'button, on its own'); continue
        need = {'b': 'SE_INC', 'm': 'SE_INC', 'e': 'SE_INC', 'c': 'SE_INC', 'u': 'SE_INC', 'n': 'SE_SLIDE', 's': 'SE_ROW', 'k': 'SE_ROW'}[r['k']]; h = None
        for tr in range(5):
            v = T.dumpv(); P = v.presses(W_, H_) if v else []; f = [p for p in P if p['name'] == need and p['f'] == r['i'] and p['h'] > 18]
            if f and all(p['y'] + p['h'] < H_ - 40 or float(v.st['sc']) >= float(v.st['max']) - 1 for p in f):
                y = -1
                while f and abs(f[-1]['y'] - y) > .5: y = f[-1]['y']; c.wait(.25); v = T.dumpv(); f = [p for p in v.presses(W_, H_) if p['name'] == need and p['f'] == r['i'] and p['h'] > 18]
                if f: h = f[-1]; break
            c.cmd(f"qwl_scroll {r['i'] and max(0, float(v.st['sc']) + 150)}" if v else 'qwl_go home'); c.wait(.3)
        if not h: o['res'] = 'NOT FOUND'; e = c.errors(); o['err'] = e; continue
        if r['k'] == 'k':
            K = next(key); T.press(h, .25); c.key(K); c.wait(.3); w = T.dumpv(); o['key'] = K; tx = w.texts(); o['shown'] = [x for x in tx if x == K.replace('KP_1', 'KP_END').replace('KP_2', 'KP_DOWNARROW').replace('KP_3', 'KP_PGDN')]; p = len(c.con()); c.cmd(f'bind {K}' if K[0] == 'F' else f'bind {o["shown"][0] if o["shown"] else K}'); c.wait(.15); o['got'] = c.con()[p:].strip()[-120:]; o['res'] = 'ok' if r['var'].lower() in o['got'].lower() and 'PRESS A KEY' not in tx else 'FAIL'; e = c.errors(); o['err'] = e; e and T.go(f'settings all {t}.{g}', .9); continue
        if r['k'] == 'u': vars_ = {'AutoSW': ['w_switch', 'b_switch'], 'AlwaysRun': ['cl_forwardspeed', 'cl_backspeed', 'cl_sidespeed'], 'InvertMouse': ['m_pitch'], 'GFXPreset': ['cl_deadbodyfilter', 'cl_muzzleflash', 'gl_max_size'], 'Fpslimit': ['cl_maxfps']}.get(r['var'], ['vid_fullscreen'])
        else: vars_ = [r['var']]
        a = cv(*vars_)
        if r['k'] == 'n': fr = .25 if num(a[r['var']]) is None or not isinstance(num(a[r['var']]), float) or (num(a[r['var']]) - float(r['lo'])) / (float(r['hi']) - float(r['lo'])) > .5 else .75; h = dict(h, at=(round(h['x'] + 8 * h['w'] / 246 + 230 * h['w'] / 246 * fr), h['at'][1]))
        T.press(h, SLOW)
        if r['k'] == 's':
            [c.key('BackSpace') for _ in range(min(40, len(a[r['var']] or '')))]; new = 'test7' if r['var'] not in ('m_yaw', 'm_pitch') else '0.03'; [c.key({'.': 'period'}.get(ch, ch)) for ch in new]; c.wait(.1); c.key('Return'); c.wait(.25)
        b = cv(*vars_); w = T.dumpv(); row = [x['s'] for x in w.t if x['a'] > .1 and h['y'] <= x['y'] + x['h'] / 2 <= h['y'] + h['h']]; o.update(before=a, after=b, row=row[:5]); x = r['x'].split('^'); a0, b0 = a[vars_[0]], b[vars_[0]]
        if a0 is None: o['res'] = 'NOT IN EZQUAKE'
        elif r['k'] == 'u': o['res'] = 'ok' if a != b else 'look into'
        elif r['k'] == 'b': o['res'] = 'ok' if same(b0, '0' if nz(a0) else '1') else 'FAIL'
        elif r['k'] in 'mc': lo, hi = (0, len(x) - 1) if r['k'] == 'm' else (-1, 16); q = nz(a0) + 1; q = lo if q > hi else q; o['res'] = 'ok' if same(b0, f'{q:g}') else 'FAIL'; o['want'] = q
        elif r['k'] == 'e': L = [y.lower() for y in x[1::2]]; q = (L.index(a0.lower()) + 1) % len(L) if a0.lower() in L else 0; o['want'] = L[q]; o['res'] = 'ok' if same(b0.lower(), L[q]) else 'FAIL'; o['show'] = x[0::2][q]
        elif r['k'] == 'n': q = float(r['lo']) + (float(r['hi']) - float(r['lo'])) * fr; o['want'] = q; o['res'] = 'ok' if isinstance(num(b0), float) and abs(num(b0) - q) <= max(float(r['step'] or 0), (float(r['hi']) - float(r['lo'])) * .02) and not same(a0, b0) else 'FAIL'
        else: o['res'] = 'ok' if same(b0, new) else 'FAIL'
        e = c.errors(); o['err'] = e
        if e: o['res'] = 'SCRIPT ERROR'; T.go(f'settings all {t}.{g}', .9)
print(lane, collections.Counter(o['res'] for o in out), f'{time.time() - c.t0:.0f} s', flush=True)
json.dump(out, open(Q/f'run/mt/{OUT}pre-{lane}.json', 'w'))
ks = [o for o in out if o['res'] == 'ok' and o['k'] not in 'uk']; b = {}; [b.update(cv(*[o['var'] for o in ks[i:i + 25]])) for i in range(0, len(ks), 25)]
c.cmd('cfg_save'); c.wait(1.5); T.c.close(); c = T.start(keep=True); a = {}; [a.update(cv(*[o['var'] for o in ks[i:i + 25]])) for i in range(0, len(ks), 25)]
for o in ks:
    o['kept'] = [b[o['var']], a[o['var']]]
    if not same(b[o['var']] or '0', a[o['var']] or '0'): o['res'] = 'CAME NOT BACK'
for o in [o for o in out if o['res'] == 'ok' and o['k'] == 'k']:
    p = len(c.con()); c.cmd(f"bind {o['shown'][0] if o.get('shown') else o['key']}"); c.wait(.08); o['kept'] = c.con()[p:].strip()[-90:]
json.dump(out, open(Q/f'run/mt/{OUT}-{lane}.json', 'w')); print(lane, collections.Counter(o['res'] for o in out), f'{time.time() - c.t0:.0f} s', flush=True)
for o in out:
    if o['res'] != 'ok' and not o['res'].startswith('SKIP'): print('  ', lane, o['res'], o['tab'], o['grp'], o['k'], o['lab'], o['var'], {k: o.get(k) for k in ('before', 'after', 'want', 'row', 'got', 'shown', 'kept', 'err') if o.get(k)}, flush=True)
T.stop()
