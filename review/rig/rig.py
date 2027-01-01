"""The review's client: ezquake-dbg in an X server of its own, told what to do through its stdin, in real time.
c = Client('name', api); c.cmd('qwl_go home'); c.wait(1.5); c.perf('home'); c.errors(); c.shot('x'); c.close()"""
import os, sys, subprocess, time, re, pathlib, struct, threading, signal, atexit
Q = pathlib.Path.home()/'qwl-menuqc'
def names(dat=None):
    d = pathlib.Path(dat or Q/'menu/menu.dat').read_bytes(); hd = struct.unpack('<14i', d[:56]); of_, ost = hd[8], hd[10]
    def fn(i):
        n = struct.unpack('<i', d[of_ + i*36 + 16:of_ + i*36 + 20])[0]; return d[ost+n:d.index(b'\0', ost+n)].decode('latin1')
    return fn
class Client:
    def __init__(s, name, api='http://127.0.0.1:8001', size=(960, 540), args=(), signed=True, base=None, eng=os.environ.get('ENG', 'ezquake-dbgm'), fps=60, who='session.txt', dat=None, env={}):
        s.name = name; s.B = pathlib.Path(base) if base else Q/f'run/base-ui/{name}'
        if not base: s.B.mkdir(parents=True, exist_ok=True); subprocess.run(['rsync', '-a', '--delete', str(Q/'run/base-menu')+'/', str(s.B)+'/'], check=True)
        if dat: (s.B/'qw/menu.dat').unlink(); (s.B/'qw/menu.dat').write_bytes(pathlib.Path(dat).read_bytes())
        tok = s.B/'qw/data/qwleague_menu.txt'; s.tok = tok
        if signed is None: pass      # (what the menu itself kept)
        elif signed: tok.write_text(re.search(r'qwl_session=([^ ;\s]+)', (Q/f'run/{who}').read_text())[1] + '\n')
        else: tok.unlink(missing_ok=True)
        s.home = Q/f'run/homes/rig-{name}'; s.home.mkdir(parents=True, exist_ok=True); s.log = Q/f'run/shots/rig-{name}.log'; s.pos = 0
        (s.B/'qw/qconsole.log').unlink(missing_ok=True)
        import random
        for k in random.sample(range(60, 200), 60):      # (a number of our own: :0 is the desktop's)
            if os.path.exists(f'/tmp/.X{k}-lock') or os.path.exists(f'/tmp/.X11-unix/X{k}'): continue
            s.xv = subprocess.Popen(['Xvfb', f':{k}', '-screen', '0', f'{size[0]+40}x{size[1]+60}x24'], stderr=subprocess.DEVNULL); time.sleep(.5)
            if s.xv.poll() is None: break
        s.disp = f':{k}'
        s.env = dict(os.environ, DISPLAY=s.disp, HOME=str(s.home), QWL_RIG='1', SDL_AUDIODRIVER='dummy', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS='2', https_proxy='http://127.0.0.1:9')      # (nothing leaves this machine by https)
        s.env.update({}); s.env.pop('WAYLAND_DISPLAY', None); s.env.update(env)
        s.p = subprocess.Popen([str(Q/eng/'build/ezquake-linux-x86_64'), '-basedir', str(s.B), '-condebug', '-window', '-width', str(size[0]), '-height', str(size[1]), '+vid_vsync', '0', '+cl_maxfps', str(fps), '+cl_maxfps_menu', str(fps),
            '+pr_enable_uriget', '1', '+qwl_api', api, '+qwl_noorb', '1', '+qwl_nosplash', '1', *args], env=s.env, stdin=subprocess.PIPE, stdout=open(s.log, 'wb'), stderr=subprocess.STDOUT)
        s.fn = names(dat); s.t0 = time.time()
        if threading.current_thread() is threading.main_thread(): signal.signal(signal.SIGTERM, lambda *a: sys.exit(1))
        atexit.register(lambda: [q.kill() for q in (s.p, s.xv) if q.poll() is None])      # (a script that breaks leaves nothing running)
    def cmd(s, *lines):
        try: [s.p.stdin.write((l + '\n').encode('latin1')) for l in lines]; s.p.stdin.flush()
        except (BrokenPipeError, OSError): pass
    def wait(s, t): time.sleep(t)
    def text(s): return s.log.read_bytes().decode('latin1')
    def con(s):
        f = s.B/'qw/qconsole.log'; return f.read_bytes().decode('latin1') if f.exists() else ''
    def ask(s, pat, line, secs=8):
        n = len(re.findall(pat, s.text())); s.cmd(line); end = time.time() + secs
        while time.time() < end and s.p.poll() is None:
            m = list(re.finditer(pat, s.text()))
            if len(m) > n: return m[-1]
            time.sleep(.05)
    def alive(s): return s.p.poll() is None and s.ask(r'RIG here loaded (\d)', '@here') is not None
    def perf(s, what='x'):
        m = s.ask(r'RIG perf\s+\S+ web (\d+) (\S+) (\S+) draw (\d+) (\S+) (\S+)', f'@perf {what}'); return tuple(map(float, m.groups())) if m else None
    def g(s, *names):      # the menu's own variables
        out = []
        for n in names:
            m = s.ask(r'RIG g ' + re.escape(n.split('#')[0]) + r" (?:= )?(.*)\n", '@g ' + n); out.append(m[1] if m else None)
        return out if len(out) > 1 else out[0]
    def cov(s):      # the names of the functions that have run (since the menu was loaded); all go to rig/cov/<name>.txt
        s.ask(r'RIG cov of (\d+)', '@cov'); got = {s.fn(int(x)) for x in re.findall(r'RIG ran (\d+)', s.text())}; f = Q/'review/rig/cov'; f.mkdir(exist_ok=True); f = f/f'{s.name}.txt'
        got |= set(f.read_text().split('\n')) if f.exists() else set(); f.write_text('\n'.join(sorted(got))); return got
    def nokeys(s):      # keys asked for that weren't in the answer: into rig/nokey/<name>.txt
        f = Q/'review/rig/nokey'; f.mkdir(exist_ok=True); f = f/f'{s.name}.txt'; got = set(f.read_text().split('\n')) if f.exists() else set()
        for m in re.finditer(r'RIG nokey (\S*) FN((?: \d+)*) HAS(.*)', s.text()): fs = [x for x in (s.fn(int(k)) for k in m[2].split()) if x not in ('J', 'JF', 'JS', 'JB', 'JLen')]; got.add(f"{m[1]}\t{' < '.join(fs[:3])}\t{m[3].strip()}")
        f.write_text('\n'.join(sorted(got)))
    def ga(s, names):      # many variables in one go
        n0 = len(s.text()); s.cmd(*[f'@g {n}' for n in names]); got = {}
        for _ in range(60):
            s.wait(.05)
            if s.text()[n0:].count('RIG g ') >= len(names): break
        for m in re.finditer(r"RIG g (\S+) (?:= (.*)|\?)", s.text()[n0:]): got.setdefault(m[1], []).append(m[2])
        return got
    def errors(s):      # since last asked: (what, who called whom)
        t = s.text(); new = t[s.pos:]; s.pos = len(t); out = []
        for m in re.finditer(r'MENUQC ERROR: ([^\n]*)((?:\n  FN \d+)*)', new): out.append((m[1][:90], ' < '.join(s.fn(int(x)) for x in re.findall(r'FN (\d+)', m[2])[:7])))
        return out
    def click(s, x, y, b=1, hold=.07):      # where the picture has it (the window's at 3, 39 of the screen); the menu's pointer goes by movement: from the corner
        sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
        d = s.__dict__.setdefault('d', None) or display.Display(s.disp); s.d = d
        xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.15); xtest.fake_input(d, X.MotionNotify, 1, x=int(x)-3, y=int(y)-39); d.sync(); time.sleep(.3)
        if not b: return
        xtest.fake_input(d, X.ButtonPress, b); d.sync(); time.sleep(hold); xtest.fake_input(d, X.ButtonRelease, b); d.sync()
    def move(s, x, y): s.click(x, y, b=0)
    def drag(s, x, y, x2, y2, steps=8):      # pressed at one place, let go at another
        s.move(x, y); from Xlib import X; from Xlib.ext import xtest; d = s.d
        xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.15)
        for i in range(steps): a, b = [(q * i // steps, q * (i + 1) // steps) for q in (x2 - x, y2 - y)]; xtest.fake_input(d, X.MotionNotify, 1, x=a[1] - a[0], y=b[1] - b[0]); d.sync(); time.sleep(.06)
        time.sleep(.2); xtest.fake_input(d, X.ButtonRelease, 1); d.sync()
    def key(s, k):
        sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X, XK; from Xlib.ext import xtest
        d = s.__dict__.setdefault('d', None) or display.Display(s.disp); s.d = d; c = d.keysym_to_keycode(XK.string_to_keysym(k)); xtest.fake_input(d, X.KeyPress, c); d.sync(); time.sleep(.06); xtest.fake_input(d, X.KeyRelease, c); d.sync()
    def shot(s, f): subprocess.run(['import', '-window', 'root', str(f)], env=s.env)
    def close(s):
        if s.p.poll() is None: s.cov()
        s.nokeys()
        for p in (s.p, s.xv):
            if p.poll() is None: p.terminate()
        time.sleep(.3)
        for p in (s.p, s.xv):
            if p.poll() is None: p.kill()
