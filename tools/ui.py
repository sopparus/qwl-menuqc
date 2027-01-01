"""ui.py <display no> <name> "<startup commands>" "<cvars to watch>" step... : the menu worked by real mouse and key events in a
1600x900 window. Steps: c<x>,<y> click, d<x>,<y>,<x2>,<y2> drag, m<x>,<y> move, k<Keysym>[*n] press, t<text> type, w<secs> wait, s<name> picture, W<±n> wheel.
Prints the watched cvars as they change (the menu's qwl_watch) and any script error."""
import os, sys, time, subprocess, pathlib, re
Q = pathlib.Path.home()/'qwl-menuqc'; sys.path.insert(0, str(Q/'run/pyx'))
from Xlib import display, X, XK
from Xlib.ext import xtest
n, name, cmds, watch, *steps = sys.argv[1:]; W, H = 1600, 900
home = Q/f'run/homes/ui-{name}'; home.mkdir(parents=True, exist_ok=True); log = open(Q/f'run/shots/ui-{name}.log', 'w+')
xs = subprocess.Popen(['Xvfb', f':{n}', '-screen', '0', f'{W}x{H}x24'], stderr=subprocess.DEVNULL); time.sleep(.7)
env = dict(os.environ, DISPLAY=f':{n}', HOME=str(home), SDL_AUDIODRIVER='dummy', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS='3'); env.pop('WAYLAND_DISPLAY', None)
ck = (Q/('run/session.txt' if 'SES' in os.environ else 'run/session2.txt')).read_text(); env['QWL_SESSION'] = re.search(r'qwl_session=([^ ;\s]+)', ck)[1]
B = Q/f'run/base-ui/{name}'; B.mkdir(parents=True, exist_ok=True); subprocess.run(['rsync', '-a', '--delete', str(Q/'run/base-menu')+'/', str(B)+'/'], check=True)
if 'SES' not in os.environ: (B/'qw/data/qwleague_menu.txt').write_text(env['QWL_SESSION']+'\n')      # (its own copy of the game, signed in as Milton; SES=blaze: Blaze)
clog = B/'qw/qconsole.log'; pos0 = clog.stat().st_size if clog.exists() else 0
cl = subprocess.Popen(['stdbuf', '-oL', '-eL', str(Q/os.environ.get('ENG', 'ezquake-dbg')/'build/ezquake-linux-x86_64'), '-basedir', str(B), *os.environ.get('XARGS', '').split(), '-condebug', '-window', '-width', str(W), '-height', str(H), '+vid_vsync', '0', '+cl_maxfps', '60', '+cl_maxfps_menu', '60',
    '+pr_enable_uriget', '1', '+qwl_api', 'http://127.0.0.1:8001', '+qwl_noorb', '1', '+qwl_nosplash', '1', '+qwl_watch', f'"UI{name} {watch}"', *re.findall(r'\S+', cmds)], env=env, stdout=log, stderr=subprocess.STDOUT)
try:
    time.sleep(float(os.environ.get('AT', 5))); d = display.Display(f':{n}'); pos = 0
    def told():
        global pos
        s = clog.read_bytes()[pos0:].decode('latin1'); new = s[pos:]; pos = len(s)
        return ' | '.join(x for x in new.split('\n') if (x.startswith('watch ') and f'UI{name}=' in x) or re.match(r'.*(ERROR|rror:)', x)).replace(f'watch UI{name}= ', '')
    def btn(b, down): xtest.fake_input(d, X.ButtonPress if down else X.ButtonRelease, b); d.sync()
    def to(x, y): xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.12); xtest.fake_input(d, X.MotionNotify, 1, x=int(x)-3, y=int(y)-39); d.sync(); time.sleep(.25)
    def key(k): c = d.keysym_to_keycode(XK.string_to_keysym(k)); xtest.fake_input(d, X.KeyPress, c); d.sync(); time.sleep(.05); xtest.fake_input(d, X.KeyRelease, c); d.sync(); time.sleep(.05)
    for st in steps:
        o, a = st[0], st[1:]
        if o == 'c': to(*map(float, a.split(','))); btn(1, 1); time.sleep(.07); btn(1, 0)
        elif o == 'd': x, y, x2, y2 = map(float, a.split(',')); to(x, y); btn(1, 1); time.sleep(.1); [(xtest.fake_input(d, X.MotionNotify, 1, x=int((x2-x)/5), y=int((y2-y)/5)), d.sync(), time.sleep(.06)) for _ in range(5)]; time.sleep(.1); btn(1, 0)
        elif o == 'm': to(*map(float, a.split(',')))
        elif o == 'k': k, _, c = a.partition('*'); [key(k) for _ in range(int(c or 1))]
        elif o == 't': [key({' ': 'space', '-': 'minus', '.': 'period', '_': 'underscore'}.get(ch, ch)) for ch in a]
        elif o == 'w': time.sleep(float(a))
        elif o == 'W': [(btn(4 if int(a) < 0 else 5, 1), btn(4 if int(a) < 0 else 5, 0), time.sleep(.04)) for _ in range(abs(int(a)))]
        elif o == 's': subprocess.run(['import', '-window', 'root', str(Q/f'run/shots/ui-{name}-{a}.png')], env=env)
        time.sleep(.3); t = told(); print(f'{st:24.24}', t, flush=True)
        if cl.poll() is not None: print('CLIENT GONE', cl.returncode); break
finally:
    cl.terminate(); time.sleep(.3); cl.kill(); xs.terminate()
