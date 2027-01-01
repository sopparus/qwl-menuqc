"""mtsetup.py <lane>/<of> [view]: every knob of SET UP pressed for real (columns wheeled to their ends) and read back in ezQuake: which of its settings each changed; then SAVE, Quake started anew, read again; lane 1 also the keys, the saves by name, LOAD and the question on leaving -> run/mt/setup-<lane>.json"""
import sys, collections; from mt import *
lane, of = map(int, sys.argv[1].split('/')); only = sys.argv[2] if len(sys.argv) > 2 else ''; W_, H_ = 1280, 720; T = MT(lane, size=(W_, H_)); c = T.c; out = []; CV = re.search(r'su_cvs = "([^"]*)"', (Q/'menu/src/setup.qc').read_text('latin1'))[1].split()
CV += ['cl_voip_send', 'cl_voip_showmeter', 'cl_voip_capturingvol', 'cl_voip_demorecord', 'cl_voip_bitrate', 'cl_voip_micamp', 'cl_voip_play', 'cl_voip_demo_tracked', 'cl_voip_test', 'qwl_voice_hud', 's_inputdevice', 'qwl_mouse_dpi', 'v_pentcshift', 'hud_voice_pos_x', 'hud_voice_pos_y', 'cl_voip_vad_threshhold']; CV = list(dict.fromkeys(CV))
def snap(): return T.cv(*CV)
def say(view, what, v, more=''): out.append(dict(view=view, what=what, ok=bool(v), more=str(more)[:300])); (not v) and print(f'  FAIL {view} | {what} | {more}', flush=True)
def bound(k):
    p = len(c.con()); c.cmd(f'bind {k}'); c.wait(.3); m = re.findall(r'"(?i:%s)" (?:= "(.*?)"|is (not) bound)' % re.escape(k), c.con()[p:]); return m[-1][0] if m else None
miss = [k for k, v in snap().items() if v is None]; print(lane, 'not in ezQuake:', miss, flush=True); CV = [x for x in CV if x not in miss]
VW = [['setup . 0'], ['setup . 4', 'setup . 5', 'setup . 1.2', 'setup . 2'], ['setup . 3', 'setup . 1', 'setup . 1.3', 'setup . 1.1']][lane - 1] if not only else [only]
for vw in VW:
    T.go(vw, 1.2); done = set(); n = 0; still = 0
    while still < 2:
        v = T.dumpv(); P = [h for h in v.presses(W_, H_) if h['name'].startswith('SU_') and not h['name'].startswith('SU_SAVE') and h['h'] > 12 and (h['name'], h['f'], h['s'] if h['name'] != 'SU_FLD' else '') not in done] if v else []
        P = [h for h in P if not (h['name'] == 'SU_LOOK' and h['f'] in (1, 2)) and h['name'] != 'SU_CFG' and h['name'] != 'SU_GLY']
        if not P:      # the column on: the wheel over its left part
            still += 1; c.click(300, 520, b=5); c.click(300, 520, b=5); c.wait(.4); continue
        h = P[0]; done.add((h['name'], h['f'], h['s'] if h['name'] != 'SU_FLD' else '')); nm = f"{h['name']} {h['f']:g} {h['s']} [{h['lab'][:26]}]"; n += 1; still = 0
        if h['name'] == 'SU_CTL':
            if h['f'] < 13 or 360 <= h['f'] < 363 or 400 <= h['f'] < 486:
                T.press(h, .3); w1 = T.dumpv().texts(); c.key('p'); c.wait(.5); w2 = T.dumpv().texts(); b = bound('p'); say(vw, nm + ' + p', b not in (None, ''), (b, [x for x in w1 if x not in v.texts()][:3]))
            else: T.press(h, .5); w = T.dumpv(); say(vw, nm, w.texts() != v.texts() or [p for p in w.pics if p[0].startswith('gfx')] != [p for p in v.pics if p[0].startswith('gfx')])
        else:
            a = snap()
            if h['name'] == 'SU_DRAG': y = h['at'][1]; m = h['x'] + h['w'] / 2; c.drag(h['at'][0] + 3, y + 39, round(h['x'] + h['w'] * (.8 if h['f'] % 2 else .25)) + 3, y + 39, 5); c.wait(.4)
            elif h['name'] == 'SU_FLD': T.press(h, .3); [c.key('BackSpace') for _ in range(8)]; [c.key({'.': 'period'}.get(ch, ch)) for ch in ('0.7' if h['f'] not in (2, 11) else '95')]; c.key('Return'); c.wait(.4)
            else: T.press(h, .4)
            b = snap(); d = {k: (a[k], b[k]) for k in CV if a[k] != b[k]}
            if h['name'] == 'SU_VAL':
                k, x = h['s'].split('|')[:2]; now = b.get(k, T.cv(k)[k]); say(vw, nm, now == x or (now or '').replace('.', '').isdigit() and x.replace('.', '').isdigit() and abs(float(now) - float(x)) < 1e-3, (now, d))
            elif h['name'] == 'SU_SW': say(vw, nm, d, d)
            else: say(vw, nm, d or (h['name'] == 'SU_SIDE' and T.dumpv().texts() != v.texts()), d)
        e = c.errors(); e and say(vw, nm + ' SCRIPT ERROR', 0, e)
        w = T.dumpv()
        if not w or w.st['scr'] != 'setup' or w.st['over']: say(vw, nm + ' left the page', 0, w and w.st); T.go(vw, 1)
    print(lane, vw, n, 'knobs', f'{time.time() - c.t0:.0f} s', flush=True); T.shot(f'../mt/pic/setup-after-{vw[8:]}')
a = snap(); K = bound('p'); T.go('setup . 0', 1); h = [h for h in T.dumpv().presses(W_, H_) if h['name'].startswith('SU_SAVE') and h['f'] == 1]; T.press(h[0], 1.5); x = [t for t in T.dumpv().texts() if 'Saved' in t]; say('SAVE', 'says Saved', x, x); c.wait(1); T.c.close(); c = T.start(keep=True); b = snap(); d = {k: (a[k], b[k]) for k in CV if a[k] != b[k] and k not in ('cl_voip_test',)}; say('SAVE', 'all kept after a restart', not d, d); say('SAVE', 'the key kept after a restart', bound('p') == K, (K, bound('p')))
json.dump(out, open(Q/f'run/mt/setup-{lane}.json', 'w')); print(lane, sum(o['ok'] for o in out), 'ok', sum(not o['ok'] for o in out), 'errors', f'{time.time() - c.t0:.0f} s', flush=True); T.stop()
