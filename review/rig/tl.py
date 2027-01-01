"""tl.py <port>: a click on the replay's timeline: does it go where the pointer is?"""
import os
import sys; import match as M; from match import *
sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); ctl(demo=1); c = Client(f'tl{PORT}', API, dat=os.environ.get('DAT')); c.wait(5); c.cmd('qwl_go match 282 0'); c.wait(3); c.click(259, 440); c.wait(7)
f = lambda *n: [float(x) for x in c.g(*n)]
v, CW, x0, w, ch = f('ui_v', 'CW', 'tl_x', 'tl_w', 'CH'); k = f('ui_px', 'ui_v')[0]; ty = (ch - 64 - 40) * k; ln = c.g('rp_b'); print('ui_v', v, 'CW', CW, 'timeline from', x0 * k, 'width', w * k, 'height', ty, 'length', ln)
d = display.Display(c.disp)
def mv(x, y): xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.2); xtest.fake_input(d, X.MotionNotify, 1, x=int(x), y=int(y)); d.sync(); time.sleep(.5)
for p in (.25, .5, .75):
    x = (x0 + w * p) * k; mv(x, ty); a = c.g('rp_mx', 'rp_my', 'hit_now', 'rp_cur'); xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.07); xtest.fake_input(d, X.ButtonRelease, 1); d.sync(); time.sleep(.3); c.shot(S + f'tl{int(p*100)}.png')
    print(f'the pointer at {p:.0%} of the timeline (should be {600*p:.0f} s): the pointer {float(a[0])/v*k:.0f},{float(a[1])/v*k:.0f} wanted {x:.0f},{ty:.0f}, hit {a[2]}, rp_cur {a[3]} ->', c.g('rp_cur'), flush=True); c.wait(3)
print(c.errors()); c.close()
