"""dumps.py [-o|-v] <page>...: what a frame of each page draws, in the original and in ours, at 1920x1080 with the same data -> run/dump/{o,v}/<page>.txt (dumpdiff.py compares). -o / -v: only the one. A page: the original's commands | ours (steps ;-split: "cmd …", "scroll n", else qwl_go's words)"""
import sys, os, subprocess, time, re, random, threading, shutil
from rig import Client, Q
SZ = tuple(map(int, os.environ.get('SIZE', '1920x1080').split('x'))); API = os.environ.get('API', 'http://127.0.0.1:8001'); D = Q/'run/dump'
P = {
 'home': ('qwl_tab home', 'home'), 'play': ('qwl_tab play', 'play'), 'ladder': ('qwl_tab ladder', 'ladder'), 'shop': ('qwl_tab shop', 'shop'), 'clans': ('qwl_tab clans', 'clans'), 'clips': ('qwl_tab clips', 'clips'), 'tourn': ('qwl_tab tournaments', 'tournaments'),
 'recent': ('qwl_tab recent', 'recent'), 'active': ('qwl_tab active', 'active'), 'schedule': ('qwl_tab schedule', 'schedule'), 'settings': ('qwl_tab settings', 'settings'), 'clan': ('qwl_clan 0', 'clan CLAN'),
 **{f'p{i}': (f'qwl_profile "" {i}', f'profile . {i}') for i in range(8)},
 **{f'set{i}': (f'qwl_settings_tab {i}', f'settings all {i}') for i in range(8)}, **{f'wiz{i}': (f'qwl_setup_tab {i}', f'setup . {i}') for i in range(8)}, **{f'look{i}': (f'qwl_setup_tab 1 {i}', f'setup . 1.{i}') for i in range(4)},
 **{f't{i}': (f'qwl_tour winter-cup {i}', f'event winter-cup {i}') for i in (0, 1, 2, 4, 5)}, 't3': ('qwl_tour autumn-duel 3', 'event autumn-duel 3'), 'm224': ('qwl_match 224', 'match 224'), 'm230': ('qwl_match 230', 'match 230'),
 **{f's{i}{g}': (f'qwl_settings_tab {i} {g}', f'settings all {i}.{g}') for i in range(7) for g in range(1, 9)},      # a settings page's group
 'shcov': ('qwl_tab shop;click 307,124', 'shop . 1'), 'shfra': ('qwl_tab shop;click 460,124', 'shop . 2'), 'shava': ('qwl_tab shop;click 620,124', 'shop . 3'), 'shleg': ('qwl_tab shop;click 780,124', 'shop . 4'),
 'friends': ('qwl_tab home; qwl_friends 1', 'home . 0 friends'), 'bell': ('qwl_tab home; qwl_notify 1', 'home . 0 bell'), 'news': ('qwl_tab home; qwl_news 1', 'home . 0 news'),
}
def pages(names):      # <page>[+n][@x,y | ~x,y | _s]…[=name]: scrolled n, then clicked at (@) or pointed at (~) places of the picture, or waited; kept as <name>
    out = []
    for n in names:
        n, _, nm = n.partition('='); b = re.match(r'[a-z0-9]+', n)[0]; o, v = P[b]; s = re.search(r'\+(\d+)', n); steps = ''.join(f';click {a[1:]}' if a[0] == '@' else f';point {a[1:]}' if a[0] == '~' else f';wait {a[1:]}' for a in re.findall(r'[@~]\d+,\d+|_[\d.]+', n))
        nm = nm or re.sub(r'[@~,]', '-', n); s = s and s[1]; out.append((nm, o + (f'; qwl_scroll {s}' if s else '') + steps, v + (f';scroll {s}' if s else '') + steps))
    return out
def fork(L):
    b = D/'o'/f'x{LANE}'; nm = f'dumps{LANE}'; h = Q/f'run/homes/fork-{nm}'; h.mkdir(parents=True, exist_ok=True); ses = (Q/'run/session.txt').read_text(); k = next(k for k in random.sample(range(200, 300), 50) if not os.path.exists(f'/tmp/.X{k}-lock'))
    xv = subprocess.Popen(['Xvfb', f':{k}', '-screen', '0', f'{SZ[0]+40}x{SZ[1]+90}x24'], stderr=subprocess.DEVNULL); time.sleep(.5)
    e = dict(os.environ, DISPLAY=f':{k}', HOME=str(h), SDL_AUDIODRIVER='dummy', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS=os.environ.get('LP', '3'), QWL_API=API, QWL_SESSION=re.search(r'qwl_session=([^ ;\s]+)', ses)[1], QWL_CSRF=re.search(r'qwl_csrf=([^ ;\s]+)', ses)[1], QWL_DUMP=str(b)); e.pop('WAYLAND_DISPLAY', None)
    for f in (D/'o').glob(f'x{LANE}.*'): f.unlink()
    p = subprocess.Popen([str(Q/'fork/build/ezquake-linux-x86_64'), '-basedir', str(Q/'run/base-fork'), *([] if os.environ.get('SOUND') else ['-nosound']), '-window', '-width', str(SZ[0]), '-height', str(SZ[1]), '+vid_vsync', '0', '+cl_maxfps', '60', '+cl_maxfps_menu', '60'], env=e, stdout=open(Q/f'run/shots/fork-dumps{LANE}.log', 'wb'), stderr=subprocess.STDOUT)
    def cmd(s):
        i = min([s.find(x) for x in (';click', ';point', ';wait') if x in s] or [len(s)]); put(s[:i])
        if i < len(s):
            time.sleep(1)
            for a in s[i:].strip(';').split(';'):
                w, v = a.split()
                if w == 'wait': time.sleep(float(v)); continue
                x, y = v.split(','); mouse(int(x), int(y), w == 'click'); time.sleep(.5)
            if w != 'point': mouse(5, SZ[1] - 5, 0)
    dd = []
    def mouse(x, y, press):      # the menu's pointer goes by movement: from the corner (as rig.py's)
        sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
        if not dd: dd.append(display.Display(f':{k}'))
        d = dd[0]; xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.15); xtest.fake_input(d, X.MotionNotify, 1, x=x, y=y); d.sync(); time.sleep(.3)
        if press: xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.15); xtest.fake_input(d, X.ButtonRelease, 1); d.sync()
    def esc():      # what a click opened shut again
        from Xlib import X; from Xlib.ext import xtest; d = dd[0]; k = d.keysym_to_keycode(0xff1b); xtest.fake_input(d, X.KeyPress, k); d.sync(); time.sleep(.07); xtest.fake_input(d, X.KeyRelease, k); d.sync(); time.sleep(.3)
    def put(s):
        t = b.with_suffix('.tmp'); t.write_text('\n'.join(x.strip() for x in s.split(';')) + '\n'); t.rename(b.with_suffix('.cmd'))
        for _ in range(100):
            if not b.with_suffix('.cmd').exists(): return
            time.sleep(.05)
    try:
        time.sleep(11)
        if UIS: put(f'qwl_ui_scale {UIS}')
        for n, o, _ in L: cmd(re.split(';click|;point|;wait', o)[0]); time.sleep(WARM)      # once round first: it reads its pictures as it goes
        for n, o, _ in L:
            cmd('qwl_friends 0; qwl_notify 0; qwl_news 0'); cmd(o); time.sleep(HOLD); f = D/'o'/f'x{LANE}-{n}.txt'; f.unlink(missing_ok=True); t = b.with_suffix('.tmp'); t.write_text(n + '\n'); t.rename(b.with_suffix('.go'))
            for _ in range(80):
                if f.exists() and f.read_bytes()[-4:] == b'END\n': f.rename(D/'o'/f'{n}.txt'); break
                time.sleep(.05)
            else: print('the original gave nothing for', n, flush=True)
            if SHOT: subprocess.run(['import', '-window', 'root', '-crop', f'{SZ[0]}x{SZ[1]}+3+39', '+repage', str(D/'o'/f'{n}.png')], env=e)
            if ';click' in o: esc()
    finally:
        for q in (p, xv): q.terminate()
        time.sleep(.4); [q.kill() for q in (p, xv) if q.poll() is None]
def ours(L, who='dumps'):
    who += LANE and '-' + LANE
    c = Client(who, API, size=SZ, dat=str(D/'menu.dat')); q = c.B/'qw/data'; c.wait(6)
    if UIS: c.cmd(f'qwl_ui_scale {UIS}'); c.wait(.5)
    pt = [False]
    def do(v):
        pt[0] = False
        for a in v.split(';'):
            if a.startswith('cmd '): c.cmd(a[4:])
            elif a.startswith('scroll '): c.wait(1.2); c.cmd('qwl_' + a)
            elif a.startswith('wait '): c.wait(float(a[5:]))
            elif a.startswith(('click ', 'point ')): c.wait(.8); x, y = map(int, a[6:].split(',')); (c.click(x + 3, y + 39, hold=.15) if a[0] == 'c' else c.move(x + 3, y + 39)); pt[0] = a[0] == 'p'
            else: c.cmd('qwl_go ' + a.replace('CLAN', CLAN))
    try:
        for n, _, v in L: do(re.split(';click|;point|;wait', v)[0]); c.wait(min(WARM, .9))
        for n, _, v in L:
            do(v); (';click' in v and not pt[0]) and c.move(8, SZ[1] + 34); c.wait(HOLD); f = q/f'dump-{n}.txt'; f.unlink(missing_ok=True); c.cmd(f'set qwl_dump {n}')
            for _ in range(80):
                if f.exists() and f.read_bytes()[-4:] == b'END\n': shutil.move(f, D/'v'/f'{n}.txt'); break
                time.sleep(.05)
            else: print('ours gave nothing for', n, flush=True)
            if SHOT: subprocess.run(['import', '-window', 'root', '-crop', f'{SZ[0]}x{SZ[1]}+3+39', '+repage', str(D/'v'/f'{n}.png')], env=c.env)
            if ';click' in v: c.key('Escape'); c.wait(.3)
            e = c.errors(); e and print('FAIL', n, e, flush=True)
    finally: c.close()
UIS = os.environ.get('UIS', '')      # (the interface's size: qwl_ui_scale, in both)
LANE = os.environ.get('LANE', '')      # (two runs side by side: a name of its own each)
WARM = float(os.environ.get('WARM', 1.5)); HOLD = float(os.environ.get('HOLD', 2.8)); SHOT = os.environ.get('SHOT'); CLAN = os.environ.get('CLAN', '4on4/x')
if __name__ == '__main__':
    a = sys.argv[1:]; who = [x for x in a if x in ('-o', '-v')]; L = pages([x for x in a if x not in ('-o', '-v')]); T = []
    if '-v' not in who: T.append(threading.Thread(target=fork, args=(L,)))
    if '-o' not in who: T += [threading.Thread(target=ours, args=(l, f'dumps{i or ""}')) for i, l in enumerate((L[::2], L[1::2]) if len(L) > 3 and '-v' in who else (L,)) if l]      # two at once
    [t.start() for t in T]; [t.join() for t in T]
