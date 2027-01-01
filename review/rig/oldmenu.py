"""oldmenu.py <port>: (with.sh <port> http://127.0.0.1:8004 oldmenu.py; run/api-old.sh first) a menu too old for the brain: the dialog, its keys and buttons, a match it's in, signing in"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/')
def ok(what, v, more=''): print('OK ' if v else 'FAIL', what, more, flush=True)
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); c = Client(f'ol{PORT}', API, size=(1280, 720)); c.wait(6); c.shot(S + 'old-1.png'); g = lambda *k: c.g(*k)
ok('the server says it is too old', 'new version' in g('old_say'), g('old_say', 'old_at')); s0 = g('scr', 'q_state')
for k in ('Return', 'Escape', 'space', 'Right', 'Tab'): c.key(k)
c.wait(.5); ok('keys do nothing', g('scr', 'q_state') == s0, (s0, g('scr', 'q_state')))
c.click(60, 60); c.click(400, 700); c.wait(.4); ok('a click outside does nothing', g('scr', 'q_state') == s0)
x, y = [int(v) for v in os.environ.get('COPY', '830,470').split(',')]; c.click(x, y); c.wait(.3); c.shot(S + 'old-2.png'); ok('address copied', float(g('old_copied')) > 0)
try:
    import subprocess; clip = subprocess.run(['xclip', '-o', '-selection', 'clipboard'], env=c.env, capture_output=True, text=True, timeout=3).stdout; print('   clipboard:', clip)
except Exception as e: print('   (clipboard not read:', type(e).__name__, ')')
put(ses('active', 1, 3)); c.cmd('menu_restart'); c.wait(3.5); c.shot(S + 'old-3.png'); ok('in a match: the match, not the dialog', float(g('q_state')) == 5, g('q_state', 'old_say')); put(None); c.wait(1.5)
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); c.wait(3); ok('after the match: the dialog again', float(g('old_t0')) > 0, g('q_state', 'old_t0')); c.shot(S + 'old-4.png')
print('errors in the menu:', c.errors()); x, y = [int(v) for v in os.environ.get('QUIT', '640,470').split(',')]; c.click(x, y); c.wait(1.5); ok('QUIT closes ezQuake', c.p.poll() is not None, c.p.poll()); c.close()
