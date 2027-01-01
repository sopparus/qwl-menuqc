import sys; from match import *
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); W_, H_ = (int(q) for q in os.environ.get('SZ', '1600x900').split('x')); c = Client(f'hv{PORT}', API, size=(W_, H_)); c.wait(6); c.cmd('qwl_go ' + os.environ.get('PG', 'clan 4on4/koff 0')); c.wait(3)
sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
d = display.Display(c.disp)
for a in sys.argv[2:]:
    x, y = (int(q) for q in a.split(',')); xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.2); xtest.fake_input(d, X.MotionNotify, 1, x=x - 3, y=y - 39); d.sync(); time.sleep(.5); print(a, c.g('hit_now', 'hit_next', 'ui_mouse_x', 'ui_mouse_y', 'ui_inert', 'ui_alpha', 'act_n', 'clip_on', 'ui_px'))
c.close()
