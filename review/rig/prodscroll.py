"""prodscroll.py <proxy port> <k/n>: PAGES='page about view|...' with the real site's data, scrolled to their end: review/prod/s-<page>-<n>.png"""
import sys; from match import *
sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
k, n = (int(x) for x in sys.argv[2].split('/')); O = Q/'review/prod'; L = [tuple((q.split() + ['.', '0'])[:3]) for q in os.environ['PAGES'].split('|')][k::n]; c = Client(f'ps{k}', API, size=(1600, 900)); c.wait(6); d = display.Display(c.disp)
for p, a, v in L:
    c.cmd(f'qwl_go {p} {a} {v}'); c.wait(3); xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); xtest.fake_input(d, X.MotionNotify, 1, x=800, y=500); d.sync(); nm = f"s-{p}-{a.replace('/', '_')}-{v}"; c.shot(O/f'{nm}-0.png')
    for i in range(1, int(os.environ.get('N', 4))):
        q0 = c.g('sc_pos'); 
        for _ in range(7): xtest.fake_input(d, X.ButtonPress, 5); xtest.fake_input(d, X.ButtonRelease, 5); d.sync(); time.sleep(.04)
        c.wait(1); q1 = c.g('sc_pos')
        if q0 == q1: break
        c.shot(O/f'{nm}-{i}.png')
    print(nm, 'over at', c.g('sc_pos', 'sc_max'), c.errors(), flush=True)
c.close()
