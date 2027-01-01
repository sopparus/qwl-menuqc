"""mtmatch.py <lane>/<of>: the match's screens, each state made up by the proxy anew for every press: found, vote, draw, on the way in, in a game (left), over; the queue; what each press sent and changed -> run/mt/match-<lane>.json"""
import sys, collections; from mt import *
lane, of = map(int, sys.argv[1].split('/')); W_, H_ = 1280, 720; T = MT(lane, size=(W_, H_)); c = T.c; sys.argv = ['match.py', str(T.port)]; import match as M
def ses(st, side=1, bo=3, **k):
    wait = k.pop('w', 1.6)
    def f(): c.cmd('disconnect', 'qwl_go play'); M.put(M.ses(st, side, bo, **k)); c.wait(wait)
    return f
def mock(s, *a, w=1.6, **k):
    def f(): M.put(None); c.cmd('menu_restart'); c.wait(1.2); [c.cmd(f'{x} {y}') for x, y in k.items()]; c.cmd(f'qwl_mock {s} ' + ' '.join(map(str, a))); c.wait(w)
    return f
S = {'found 1on1': ses('ready_check', w=2.2), 'found 4on4': ses('ready_check', 4, w=2.2), 'vote bo3': ses('banning', w=3.5), 'vote bo1': ses('banning', bo=1, w=3.5), 'vote 4on4': ses('banning', 4, w=3.5), 'way in': ses('spawning', w=9), 'in match, left': ses('active', w=4), 'in match 4on4, left': ses('active', 4, w=4),
     'over won': ses('finished', won=(1, 1), w=5), 'over 4on4': ses('finished', 4, won=(1, 2, 1), w=5), 'called off': ses('aborted', my_end_title='Match called off', my_end_body='Its server stopped.', w=2.5), 'search (mock)': mock('search'), 'ping offer (mock)': mock('capoffer', w=2), 'room warmup (mock)': mock('warmup', 1, w=2), 'room live (mock)': mock('live', 1, w=2), 'room warmup 4on4 (mock)': mock('warmup', 4, w=2),
     'veto (mock)': mock('veto', 1, w=3), 'board (mock)': mock('board', w=3), 'summary (mock)': mock('summary', w=3), 'progress (mock)': mock('progress', w=3), 'called off+penalty (mock)': mock('aborted', 3, w=2), 'banned (mock)': mock('aborted', 4, w=2), 'old menu (mock)': mock('old', w=2), 'sign-in (mock)': mock('signin', 1, w=2), 'sign-in code (mock)': mock('signin', 2, w=2), 'sign-in wrong (mock)': mock('signin', 5, w=2), 'sign-in failed (mock)': mock('signin', 3, w=2)}
out = []; same = lambda h, g: (h['name'], h['s']) == (g['name'], g['s']) and abs(h['f'] - g['f']) < .01
for n, (nm, make) in enumerate(S.items()):
    if n % of != lane - 1: continue
    make(); v = T.dumpv(); T.shot(f'../mt/pic/match-{nm.replace(" ", "-")}')
    if v is None: print('NO PICTURE', nm, c.errors(), flush=True); continue
    P = [h for h in v.presses(W_, H_) if h['y'] > 66 or nm.startswith('old')]; seen = collections.Counter(); Q_ = []
    for h in P:
        k = h['name'] if h['name'][:6] in ('H_PICK', 'H_BAN', 'A_PLAY') or h['name'] in ('0',) else (h['name'], h['f'], h['s']); seen[k] += 1
        if seen[k] < 2: Q_.append(h)
    print(f'{lane} {nm}: {len(P)} presses, q {v.st["q"]}', [(h['name'], h['f'], h['s'][:20], h['lab'][:30]) for h in Q_], flush=True)
    for h in Q_[:14]:
        make(); v = T.dumpv(); f = [g for g in v.presses(W_, H_) if same(h, g)] if v else []
        if not f: out.append(dict(state=nm, name=h['name'], f=h['f'], s=h['s'], lab=h['lab'], res='GONE')); continue
        T.sent(); T.press(f[0], .8); w = T.dumpv(); e = c.errors(); r = dict(state=nm, name=h['name'], f=h['f'], s=h['s'], lab=h['lab'], sent=T.sent(), err=e, alive=c.alive()); out.append(r)
        if w: r.update(chg={k: [v.st[k], w.st[k]] for k in v.st if v.st[k] != w.st[k]}, new=[x for x in w.texts() if x not in v.texts()][:8], gone=len([x for x in v.texts() if x not in w.texts()]))
        r['res'] = 'FAIL' if e or not r['alive'] else 'ok' if r['sent'] or r.get('chg') or r.get('new') or r.get('gone') or not w else 'NOTHING'
json.dump(out, open(Q/f'run/mt/match-{lane}.json', 'w')); print(lane, collections.Counter(r['res'] for r in out), f'{time.time() - c.t0:.0f} s', flush=True)
for r in out: print('   ', r['state'], '|', r['name'], r['f'], r['s'][:24], '|', r['lab'][:34], '|', r['res'], r.get('sent') or '', r.get('chg') or '', (r.get('new') or [])[:4], r.get('err') or '', flush=True)
T.stop()
