"""pvfound.py <port> [walk]: a match found in SET UP's preview (walked, or only looked at): is the pointer there, does READY take a click?"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'pf{PORT}', API, args=('+name', 'Blaze')); c.wait(5); W = 'walk' in sys.argv
V = ('pv_on', 'pv_walk', 'q_state', 'menu_open', 'hit_now', 'ui_mouse_x', 'ui_mouse_y')
c.cmd('qwl_go setup . 2'); c.wait(1.5); g = lambda: dict(zip(V, c.g(*V)))
for i in range(12):
    c.wait(.5)
    if float(c.g('pv_on')) and '4' in c.ask(r'RIG here (.*)', '@here')[1]: break
print('preview', g(), c.ask(r'RIG here (.*)', '@here')[1]); c.click(800, 300); c.wait(1); print('clicked in it', g()); c.shot(S + 'pf-0.png')
if not W: c.key('Escape'); c.wait(.8); print('ESC', g())
s = ses('ready_check', 1, 3); put(s); c.wait(3); print('found', g()); c.move(482, 450); c.wait(.4); print('the pointer on READY', g()); c.shot(S + 'pf-1.png'); log(); c.click(482, 450); c.wait(1.5); l = log(); print('OK ' if any('ready' in x for x in l) else 'FAIL', 'READY sent', g(), [x[18:90] for x in l][:6]); print(c.errors()); put(None); c.close()
