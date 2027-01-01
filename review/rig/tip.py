import os
import sys; from match import *
sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X; from Xlib.ext import xtest
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); W_, H_ = (int(q) for q in os.environ.get('SZ', '1600x900').split('x')); c = Client(f'tp{PORT}', API, size=(W_, H_), dat=os.environ.get('DAT')); c.wait(6)
for l in filter(None, os.environ.get('CMD', '').split(';')): c.cmd(l); c.wait(1)
c.cmd('qwl_go ' + os.environ.get('PG', 'match 233 2')); c.wait(3); d = display.Display(c.disp)
for i, a in enumerate(sys.argv[2:]):
    x, y = (int(q) for q in a.split(',')); xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.2); xtest.fake_input(d, X.MotionNotify, 1, x=x - 3, y=y - 39); d.sync(); time.sleep(1.2); c.shot(S + f'tp-{i}.png'); print(a, c.g('ui_v', 'ui_px', 'CW', 'CH', 'tip_on', 'hit_now'))
c.close()
