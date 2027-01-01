"""mtlist.py <lane>/<of> [WxH] [out]: every view of the menu, and all that can be pressed in each, scrolled through -> run/mt/<out>-<lane>.json (and a picture each)"""
import sys; from mt import *
lane, of = map(int, (sys.argv[1] if len(sys.argv) > 1 else '1/1').split('/')); W_, H_ = map(int, (sys.argv[2] if len(sys.argv) > 2 else '1280x720').split('x')); out = sys.argv[3] if len(sys.argv) > 3 else 'list'
VIEWS = ['home', 'play'] + [f'ladder . {i}' for i in range(5)] + [f'shop . {i}' for i in range(5)] + [f'clans . {i}' for i in range(2)] + [f'tournaments . {i}' for i in range(2)] + ['active'] + [f'recent . {i}' for i in (0, 1)] + [f'schedule . {i}' for i in range(3)] + ['clips . 0', 'clips . 1'] \
  + [f'profile . {i}' for i in range(8)] + ['profile . 7.1'] + [f'profile Locust {i}' for i in range(7)] + [f'match 282 {i}' for i in range(4)] + [f'match 231 {i}' for i in range(3)] + [f'clan 4on4/koff {i}' for i in range(4)] + [f'clan 4on4/sr {i}' for i in range(3)] + [f'event winter-cup {i}' for i in range(6)] + [f'event autumn-duel {i}' for i in range(4)] + ['event duel-open 0', 'custom', 'settings'] \
  + [f'setup . {i}' for i in range(8)] + [f'setup . 1.{i}' for i in range(1, 4)] + [f'home . 0 {o}' for o in ('friends', 'news', 'bell', 'orb')] + ['play . 0 smaps', 'settings all 7'] + [f'settings all {t}.{g}' for t in range(7) for g in range(9)]
if __name__ == '__main__':
    os.makedirs(Q/'run/mt/pic', exist_ok=True); T = MT(lane, size=(W_, H_)); got = {}; seen = set()
    for a in (T.c.cmd('menu_advanced 1'),): T.c.wait(.3)
    if len(sys.argv) > 4: VIEWS = [v for v in VIEWS if re.search(sys.argv[4], v)]      # (only those)
    for p in [v for i, v in enumerate(VIEWS) if i % of == lane - 1]:
        T.go(p, 1.3, restart=False); v = T.dumpv()
        if v is None: print('NO PICTURE', p, T.c.errors(), T.c.alive(), flush=True); T.go('home'); continue
        key = p.split('.')[0] + '|' + v.st['tab'] + '|' + v.st['sub']
        if p.startswith('settings all') and key in seen: continue      # (a group there isn't: the first again)
        seen.add(key); n = 0; R = got[p] = {'st': v.st, 'h': [], 'bad': []}; T.shot(f'../mt/pic/{out}-{re.sub("[^a-z0-9A-Z.]+", "-", p)}')
        while 1:
            have = {(h['name'], h['f'], h['s']) for h in R['h']}
            R['h'] += [dict(h, sc=float(v.st['sc'])) for h in v.presses(W_, H_) if (h['name'], h['f'], h['s']) not in have]
            R.setdefault('t', []).append([[t['s'], round(t['x']), round(t['y']), round(t['w']), round(t['h']), round(t['a'], 2), [round(q) for q in t['clip']]] for t in v.t])
            if float(v.st['sc']) >= float(v.st['max']) - 1 or n > 12: break
            n += 1; T.c.cmd(f"qwl_scroll {float(v.st['sc']) + 380}"); T.c.wait(.35); v = T.dumpv()
        e = T.c.errors(); e and print('FAIL', p, e, flush=True); e and T.go('home')
    miss = sorted({l for l in T.c.text().split('\n') if 'RIG missing' in l}); print(f'{lane}: {len(got)} views, {sum(len(r["h"]) for r in got.values())} buttons', miss, flush=True)
    json.dump(got, open(Q/f'run/mt/{out}-{lane}.json', 'w')); T.stop()
