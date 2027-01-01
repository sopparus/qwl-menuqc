"""back.py <port>: where ESC, BACKSPACE and the bar's arrow lead from every kind of page, as the original's pages have it; then the same on a server"""
import sys; from rig import *
PORT = int(sys.argv[1]); c = Client(f'back{PORT}', f'http://127.0.0.1:{PORT}', size=(960, 540)); c.wait(8); bad = 0; c.key('Shift_L')
N = 'signin play settings home ladder shop clans tourn active recent schedule clips profile match clan event custom setup'.split()
def at():
    s, t = c.g('scr', 'menu_open'); return N[int(float(s))] + ('' if t == '1' else ' (the game)')
def go(p):
    n, a, t = (p.split(':') + ['.', '0'])[:3]; c.cmd(f'qwl_go {n} {a or "."} {t or 0}'); e = time.time() + 5
    while time.time() < e and at() != dict(tournaments='tourn').get(n, n): c.wait(.1)      # (a slow frame: keys come before commands)
    c.wait(.3)
def run(what, pages, key, *want):
    global bad; go('home')
    for p in pages: go(p)
    got = []
    for w in want:
        c.key(key) if key != 'arrow' else c.click(27, 61, hold=.15); e = time.time() + 2.5
        while time.time() < e:      # (a slow frame: the press may come after the asking)
            c.wait(.3); now = at() + (':' + str(int(float(c.g(f'pg_tab[{N.index(w.split(":")[0])}]')))) if ':' in w else '')
            if now == w and (w != got[-1] if got else 1): break
        got.append(now)
    ok = got == list(want); bad += not ok; ok or print('    ', dict(zip(('over', 'drop_on', 'fld_on', 'q_state', 'mocked', 'sp_done', 'ig_t0'), c.g('over', 'drop_on', 'fld_on', 'q_state', 'mocked', 'sp_done', 'ig_t0')))); print('OK  ' if ok else 'FAIL ', what, key, got, '' if ok else want, flush=True)

def ovf(d): return int(float(d))
CASES = [('the ladder', ['shop', 'ladder'], 'Escape', 'home'), ('the ladder', ['shop', 'ladder'], 'arrow', 'home'), ('the ladder', ['shop', 'ladder'], 'BackSpace', 'home'),
    ('the shop', ['clips', 'shop'], 'Escape', 'home', 'home'), ('the shop', ['clips', 'shop'], 'BackSpace', 'shop'), ('clip', ['shop', 'clips'], 'Escape', 'home'), ('on now', ['shop', 'active'], 'Escape', 'home'), ('the schedule', ['shop', 'schedule'], 'Escape', 'home'),
    ('match', ['recent', 'match:233'], 'Escape', 'recent', 'home', 'home'), ('match', ['recent', 'match:233'], 'arrow', 'recent'), ('match to match', ['clips', 'match:233', 'match:282'], 'Escape', 'clips', 'home'),
    ('profile', ['ladder', 'profile:Locust:2', 'match:233'], 'Escape', 'profile:2', 'ladder', 'home'), ('profile to profile', ['shop', 'profile:Locust:1', 'profile:Milton:2'], 'Escape', 'profile:1', 'shop', 'home'), ('profile', ['shop', 'profile:Locust:1', 'profile:Milton:2'], 'arrow', 'profile:1', 'shop'),
    ('clan', ['profile:Locust', 'clan:1'], 'Escape', 'clans', 'home', 'home'), ('clan', ['profile:Locust', 'clan:1'], 'arrow', 'clans'), ('the clan list', ['shop', 'clans'], 'BackSpace', 'home'),
    ('tournament', ['shop', 'event:1'], 'Escape', 'tourn', 'home'), ('tournament', ['shop', 'event:1'], 'arrow', 'tourn'),
    ('settings', ['clips', 'settings'], 'Escape', 'clips', 'home'), ('settings, the list', ['clips', 'settings:all'], 'Escape', 'clips', 'home'), ('SET UP', ['clips', 'settings', 'setup'], 'Escape', 'settings', 'clips', 'home'), ('SET UP', ['clips', 'settings', 'setup'], 'arrow', 'settings')]
part = sys.argv[2:] and ovf(sys.argv[2])
if part != 2:
    for w, p, k, *want in CASES: run(w, p, k, *want)
if part != 1:
    c.cmd('map dm4'); c.wait(5); c.cmd('qwl_go home'); c.wait(.5)
    for w, p, k, *want in [('PLAY', ['play'], 'Escape', 'home', 'home (the game)'), ('HOME after a round', ['shop', 'clips'], 'Escape', 'home', 'home (the game)'), ('match', ['recent', 'match:233'], 'Escape', 'recent', 'home', 'home (the game)')]:
        run(w, p, k, *want)
print(bad, 'errors;', c.errors() or 'no script errors'); c.close()
