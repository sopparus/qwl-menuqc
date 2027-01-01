"""monkey.py <port> <seed> <secs>: clicks, keys and the wheel at random, the match's state changing under it, on a copy of the database. Every script error is told with what was done last."""
import sys, random, os; from match import *; from match import ses as S_
sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X, XK; from Xlib.ext import xtest
seed, secs = int(sys.argv[2]), float(sys.argv[3]); r = random.Random(seed); put(None); ctl(mode='cut', only='/api/logout'); W_, H_ = 960, 540
c = Client(f'mk{PORT}', API, size=(W_, H_), signed=not os.environ.get('OUT')); c.wait(6); d = display.Display(c.disp); did = []; n = 0; bad = {}; PG = 'play settings home ladder shop clans tournaments active recent schedule clips profile match clan event custom setup'.split()
if len(sys.argv) > 4: PG = sys.argv[4].split('|')
else: PG += [f'{p} {a} {v} {o}'.strip() for p, a, vs, o in (('shop', '.', range(5), ''), ('ladder', '.', range(5), ''), ('profile', '.', range(8), ''), ('profile', 'Sim_Alpha', range(7), ''), ('match', '282', range(4), ''), ('match', '231', range(3), ''), ('clan', '4on4/koff', range(4), ''), ('event', 'winter-cup', range(6), ''), ('settings', 'all', range(8), ''), ('setup', '.', range(6), ''), ('home', '.', [0], 'friends'), ('home', '.', [0], 'news'), ('home', '.', [0], 'bell'), ('play', '.', [0], 'smaps'), ('home', '.', [0], 'orb'), ('clips', '.', [0, 1], ''), ('recent', '.', [0, 1], '')) for v in vs]
def act(f, *a): did.append(' '.join(map(str, (f.__name__,) + a))); f(*a)
def click(x, y, b): xtest.fake_input(d, X.MotionNotify, 1, x=-3000, y=-3000); d.sync(); time.sleep(.03); xtest.fake_input(d, X.MotionNotify, 1, x=x, y=y); d.sync(); time.sleep(.05); xtest.fake_input(d, X.ButtonPress, b); d.sync(); time.sleep(.03); xtest.fake_input(d, X.ButtonRelease, b); d.sync()
def drag(x, y, dx, dy): xtest.fake_input(d, X.MotionNotify, 1, x=-3000, y=-3000); d.sync(); time.sleep(.03); xtest.fake_input(d, X.MotionNotify, 1, x=x, y=y); d.sync(); time.sleep(.05); xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.03); xtest.fake_input(d, X.MotionNotify, 1, x=dx, y=dy); d.sync(); time.sleep(.04); xtest.fake_input(d, X.ButtonRelease, 1); d.sync()
def key(k): q = d.keysym_to_keycode(XK.string_to_keysym(k)); xtest.fake_input(d, X.KeyPress, q); d.sync(); time.sleep(.03); xtest.fake_input(d, X.KeyRelease, q); d.sync()
def go(p): c.cmd(p.replace('mock ', 'qwl_mock ', 1) if p.startswith('mock ') else f'qwl_go {p}')
def match(st, side, bo): put(S_(st, side, bo, won=tuple(r.choice((1, 2)) for _ in range(r.randrange(bo))) if st in ('active', 'finished') else ()))
def none(): put(None)
def menu(): c.cmd('togglemenu')
if os.environ.get('PRE'):      # calls made as the player first: "METHOD path json; ..."
    tk = re.search(r'qwl_session=([^ ;\s]+)', (Q/'run/session.txt').read_text())[1]
    for q in os.environ['PRE'].split(';'):
        me, pa, *bo = q.strip().split(' ', 2); a = urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:8002/api/menu/call', data=json.dumps({'v': 1, 'token': tk, 'method': me, 'path': pa, 'body': json.loads(bo[0]) if bo else None}).encode(), headers={'Content-Type': 'application/json'})).read(); print(me, pa, a[:160])
end = time.time() + secs; t1 = time.time() + 5; t2 = time.time() + 3; chk = time.time() + 1
while time.time() < end:
    n += 1; k = r.random()
    if not os.environ.get('STILL') and time.time() > t1: t1 = time.time() + r.uniform(2, 6); (act(none) if r.random() < .55 else act(match, r.choice(('ready_check', 'banning', 'spawning', 'active', 'finished', 'aborted')), r.choice((1, 2, 4)), r.choice((1, 3, 5))))
    if time.time() > t2: t2 = time.time() + r.uniform(1.2, 3.5); act(go, r.choice(PG))
    if k < .62: act(click, r.randrange(W_), int(r.triangular(0, H_, H_ * .4)), 1)
    elif k < .72: act(click, r.randrange(W_), r.randrange(H_), r.choice((3, 4, 5, 5, 5)))
    elif k < .78: act(drag, r.randrange(W_), r.randrange(H_), r.randrange(-200, 200), r.randrange(-200, 200))
    elif k < .99: act(key, r.choice(('Escape', 'Return', 'Tab', 'Up', 'Down', 'Left', 'Right', 'Prior', 'Next', 'BackSpace', 'a', 'q', 'w', 'r', 'space', '1', 'Home', 'End', 'F1', 'F5')))
    else: act(menu)
    if n in (60, 160, 260, 360): c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/mk{seed}-{n}.png'))
    if time.time() > chk:
        chk = time.time() + 1; e = c.errors()
        if e:
            for x in e: bad.setdefault(x, did[-14:])
            c.cov(); c.cmd('menu_restart', 'togglemenu'); c.wait(3)
        if c.p.poll() is not None: print('THE CLIENT DIED, code', c.p.returncode, did[-14:], repr(c.text()[-400:])); break
cv = c.cov()
if c.p.poll() is None and not c.alive(): print('NO ANSWER:', did[-16:], subprocess.run(['ps', '-o', 'pid,stat,wchan:20,pcpu,time', '-p', str(c.p.pid)], capture_output=True, text=True).stdout); subprocess.run(f'timeout 20 gdb -p {c.p.pid} -batch -ex "bt 30" > hang-{seed}.txt 2>&1', shell=True); c.shot(f'hang-{seed}.png'); print('again in 10 s:', c.wait(10), c.alive())
if c.p.poll() is not None: print('ENDED, code', c.p.returncode, did[-16:])
print(f'seed {seed}: {len(cv)} functions reached; {n} events, {len(bad)} different errors, alive {c.p.poll() is None and c.alive()}')
for x, y in bad.items(): print('  FAIL', *x, '\n     last:', ' | '.join(y))
c.close()
