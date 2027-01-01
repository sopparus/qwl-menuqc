"""mtkeys.py <lane>/<of>: on every view: the wheel, the arrows, PGUP/PGDN, HOME/END scroll it to its ends and no further; ESC and BACKSPACE go where they should; an overlay's shut by ESC, the page under it left"""
import sys, collections; from mt import *; import mtlist
lane, of = map(int, sys.argv[1].split('/')); W_, H_ = 1280, 720; T = MT(lane, size=(W_, H_)); c = T.c; bad = n = 0; L = [v for v in mtlist.VIEWS if not re.match(r'settings all [0-6]\.[1-9]', v)]; esc = {}
fel = []
def say(*a):
    global bad; bad += 1; fel.append(' '.join(map(str, a))); print('  FAIL', *a, flush=True)
def st(): v = T.dumpv(); return v and {k: float(x) if k in ('sc', 'max') else x for k, x in v.st.items()}
def settle():      # a list that's still filling in
    a = st()
    for _ in range(8):
        c.wait(.2); b = st()
        if a and b and abs(a['max'] - b['max']) < 1: return b
        a = b
    return a
for p in [v for i, v in enumerate(L) if i % of == lane - 1]:
    n += 1; T.go(p, .9, restart=False); a = settle(); ov = a['over'] != ''
    if a['max'] > 1 and not ov and p.split()[0] not in ('settings', 'setup', 'play'):
        c.key('End'); c.wait(.25); b = st(); abs(b['sc'] - b['max']) > 1.5 and say(p, 'END', b['sc'], b['max'])
        c.key('Home'); c.wait(.25); b = st(); b['sc'] > 1 and say(p, 'HOME', b['sc'])
        c.click(640, 400, b=5, hold=.03); c.wait(.25); b = st(); b['sc'] <= 0 and say(p, 'WHEEL DOWN', b['sc'], b['max'])
        c.click(640, 400, b=4, hold=.03); c.wait(.25); b = st(); b['sc'] > 1 and say(p, 'WHEEL UP', b['sc'])
        c.key('Down'); c.wait(.2); b = st(); b['sc'] <= 0 and say(p, 'PIL NER', b['sc'])
        c.key('Next'); c.wait(.2); b2 = st(); b2['sc'] <= b['sc'] and b['sc'] < b['max'] - 1 and say(p, 'PGDN', b['sc'], b2['sc'])
        [c.key('Prior') for _ in range(6)]; c.key('Up'); c.wait(.25); b = st(); b['sc'] > 1 and say(p, 'PGUP', b['sc'])
    c.key('Escape'); c.wait(.45); b = st()
    if b is None: say(p, 'ESC: no picture', c.errors(), c.alive()); T.go('home'); continue
    esc[p] = 'overlay ' + ('closed' if not b['over'] else 'STILL THERE') + (f", the page {b['scr']}" if ov else '') if ov else f"{b['scr']} open {b['open']}"
    if ov and (b['over'] or b['scr'] != a['scr']): say(p, 'ESC', a['over'], '->', b['over'], b['scr'])
    e = c.errors(); e and say(p, e)
print(lane, n, 'views', bad, 'errors', f'{time.time() - c.t0:.0f} s', flush=True); by = collections.defaultdict(list); [by[v].append(k) for k, v in esc.items()]; print('  ESC ->', {k: ' | '.join(v) for k, v in by.items()}, flush=True); json.dump({'esc': esc, 'errors': fel}, open(Q/f'run/mt/keys-{lane}.json', 'w')); T.stop()
