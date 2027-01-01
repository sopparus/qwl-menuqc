"""mtpress.py <lane>/<of> [plan]: each press of run/mt/plan.json done with the real pointer on its page, fresh: what it changed (page, overlay, texts), what it sent, script errors -> run/mt/press-<lane>.json"""
import sys, collections; from mt import *
lane, of = map(int, sys.argv[1].split('/')); W_, H_ = 1280, 720; P = json.load(open(Q/f'run/mt/{sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] != "again" else "plan"}.json')); P = [(i, h) for i, h in enumerate(P) if i % of == lane - 1]; out = []
T = MT(lane, size=(W_, H_)); T.c.cmd('menu_advanced 1'); same = lambda h, g: (h['name'], h['s']) == (g['name'], g['s']) and abs(h['f'] - g['f']) < .01
AGAIN = 'again' in sys.argv; RES = 'again' if AGAIN else 'press'      # only those that weren't there or did nothing the last time (the menu started anew before each)
if AGAIN:
    OLD = {r['i']: r for f in sorted((Q/'run/mt').glob('press-[0-9].json')) for r in json.load(open(f))}; ALL = {(h['view'], h['name'], h['f'], h['s']): h for h in json.load(open(Q/'run/mt/plan.json'))}
    P = [(r['i'], ALL[(r['view'], r['name'], r['f'], r['s'])]) for r in OLD.values() if r['res'] in ('GONE', 'NOTHING', 'NO PICTURE', 'FAIL') and r['name'] != 'A_NONE']; P = [x for j, x in enumerate(P) if j % of == lane - 1]
def near(v, h): return {(p[0], round(p[1]), round(p[2]), round(p[3]), round(p[4])) for p in v.pics if h['x'] - 6 <= p[1] + p[3] / 2 <= h['x'] + h['w'] + 6 and h['y'] - 6 <= p[2] + p[4] / 2 <= h['y'] + h['h'] + 6}
for n, (i, h) in enumerate(P):
    T.c.cmd('disconnect') if n and out[-1].get('open') == '0' else 0; T.go(h['view'], .9, restart=AGAIN or bool(out) and out[-1].get('dirty', False)); f = [h2 for h2 in []]; v = None
    for t in range(3):
        if h['sc'] > 1: T.c.cmd(f"qwl_scroll {h['sc']}"); T.c.wait(.3)
        v = T.dumpv(); f = [g for g in v.presses(W_, H_) if same(h, g)] if v else []
        if f: break
        T.c.wait(.7)
    r = dict(i=i, view=h['view'], name=h['name'], f=h['f'], s=h['s'], lab=h['lab'], at=h['at']); out.append(r)
    if not f: r['res'] = 'GONE'; e = T.c.errors(); r['err'] = e; (e or v is None) and T.go('home', 1); continue
    T.sent(); T.press(f[0], .75); w = T.dumpv()
    if w is None: r['res'] = 'NO PICTURE'; r['err'] = T.c.errors(); r['alive'] = T.c.alive(); T.shot(f'../mt/pic/press-{i}'); T.go('home', 1); T.c.cmd('disconnect'); continue
    a, b = collections.Counter(v.texts()), collections.Counter(w.texts()); r.update(chg={k: [v.st[k], w.st[k]] for k in v.st if v.st[k] != w.st[k]}, open=w.st['open'], sent=T.sent(), new=list((b - a))[:12], gone=len(a - b), err=T.c.errors(), pics=len(set((p[0], round(p[1]), round(p[2])) for p in w.pics) ^ set((p[0], round(p[1]), round(p[2])) for p in v.pics)))
    r['dirty'] = bool(w.st['over'] or w.st['drop'] or w.st['fld'] or w.st['open'] == '0'); r['look'] = len(near(v, h) ^ near(w, h))
    r['res'] = 'FAIL' if r['err'] else 'ok' if r['chg'] or r['sent'] or r['new'] or r['gone'] else 'NOTHING'
json.dump(out, open(Q/f'run/mt/{RES}-{lane}.json', 'w')); print(lane, collections.Counter(r['res'] for r in out), f'{time.time() - T.c.t0:.0f} s', flush=True); T.stop()
