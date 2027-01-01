"""walk.py <name> <api url> <all | pages file> [part/of] [secs a page]: each page in turn; a line for every script error, and what each costs with COST=1."""
import os, sys, time, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).parent)); from rig import *
name, api, what = sys.argv[1:4]; part, of = map(int, (sys.argv[4] if len(sys.argv) > 4 else '1/1').split('/')); secs = float(sys.argv[5]) if len(sys.argv) > 5 else 1.6; P = []
def add(p, views, about='.', over=''): P.extend((p, about, str(v), over) for v in views)
if what == 'all':
    add('home', [0]); add('play', [0]); add('ladder', range(5)); add('shop', range(5)); add('clans', range(2)); add('tournaments', range(2)); add('active', [0]); add('recent', [0, 1]); add('schedule', range(3)); add('clips', [0, 1])
    add('profile', range(8)); add('profile', range(7), 'Sim_Alpha'); add('profile', [7.1]); add('match', range(4), '282'); add('match', range(3), '231'); add('clan', range(4), os.environ.get('CLAN', '4on4/koff')); add('event', range(6), os.environ.get('EVENT', 'winter-cup')); add('custom', [0]); add('settings', [0])
    add('settings', range(8), 'all'); add('home', [0], '.', 'friends'); add('home', [0], '.', 'news'); add('home', [0], '.', 'bell'); add('play', [0], '.', 'smaps'); add('home', [0], '.', 'orb'); add('setup', range(8))
else: P = [tuple((l.split() + ['.', '0', ''])[:3] + ['']) for l in open(what) if l.strip()]
P = [p for i, p in enumerate(P) if i % of == part - 1]; import urllib.request; urllib.request.urlopen(urllib.request.Request(api + '/_session', data=b'null')).read() if ':80' not in api else 0; c = Client(name, api); bad = n = 0; c.wait(2.5)
try:
    for p in P:
        if not c.alive(): print('THE CLIENT DIED vid', p, c.p.poll(), repr(c.text()[-300:]), flush=True); break
        if os.environ.get('COV'): c.cov()
        c.cmd('menu_restart'); c.wait(.7); c.cmd(f'qwl_go {p[0]} {p[1]} {p[2]} {p[3]}'); c.wait(secs * .6); c.perf(); c.wait(secs * .4); f = c.perf(); n += 1
        for e in c.errors(): bad += 1; print('FAIL', *p, '|', e[0], '|', e[1], flush=True)
        if os.environ.get('COST') and f: print(f'{f[4]:7.2f} ms (max {f[5]:.1f}) web max {f[2]:.1f}', *p, flush=True)
    if os.environ.get('COV'): c.cov()
finally: c.close()
print(f'{name}: {n} of {len(P)} pages, {bad} errors, {time.time()-c.t0:.0f} s')
