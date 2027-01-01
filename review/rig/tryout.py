"""tryout.py <port>: SET UP left with TRY IT OUT IN GAME: back to where it was opened from; with the preview up it isn't a game to go on into; with a real one it is"""
import os
from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'to{PORT}', API, size=(1280, 720)); c.wait(5); bad = 0; V = ('scr', 'over', 'pv_on', 'menu_open', 'su_n')
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
def leave(tab, what):
    c.cmd('qwl_go settings'); c.wait(1); s0 = c.g('scr'); c.cmd('qwl_go setup . %d' % tab); c.wait(1.5); c.cmd('crosshair 4', 'fov 97'); c.wait(1.6); g = dict(zip(V, c.g(*V))); c.key('Escape'); c.wait(1); print('   the question:', dict(zip(V, c.g(*V)))); c.shot(S + f'try-{tab}.png'); return s0
print('the page SETTINGS =', leave(2, 'preview')); c.wait(3); print('  ', c.ask(r'RIG here (.*)', '@here')[1])
x, y = [int(v) for v in os.environ.get('AT', '470,440').split(',')]; c.click(x, y); c.wait(2); g = dict(zip(V, c.g(*V))); ok('back, the menu up, the preview gone', g['over'] in ("''", '""', '0') and g['menu_open'] == '1' and g['pv_on'] == '0' and g['scr'] == '2', g, c.ask(r'RIG here (.*)', '@here')[1]); c.shot(S + 'try-after.png'); c.cmd('map dm4'); c.wait(6); c.cmd('qwl_go home', 'togglemenu') if c.g('menu_open')[0] == '0' else c.cmd('qwl_go home'); c.wait(1.5); print('   in a match:', dict(zip(V, c.g(*V))), c.ask(r'RIG here (.*)', '@here')[1])
c.cmd('qwl_go setup . 2'); c.wait(1.5); c.cmd('fov 103'); c.wait(1.6); c.key('Escape'); c.wait(1); print('   the question:', dict(zip(V, c.g(*V)))); c.click(x, y, hold=.2); c.wait(1.5); g = dict(zip(V, c.g(*V))); ok('in a match: on into it', g['menu_open'] == '0' and '4' in c.ask(r'RIG here (.*)', '@here')[1], g, c.ask(r'RIG here (.*)', '@here')[1])
print(c.errors() or 'no errors'); c.close()
