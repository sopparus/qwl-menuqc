"""replay.py <port>: Q45, a match found while a replay plays; Q44, a second replay asked for while the first is still on its way."""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); ctl(demo=1); c = Client(f'rp{PORT}', API, args=('+qwl_watch', 'x')); c.wait(5); c.cmd('qwl_go match 282 0'); c.wait(3)
st = lambda: (lambda m: (m[1], m[2], m[3]) if m else None)(c.ask(r'RIG here loaded (\d) state (\d) map (\S*)', '@here'))
if 'q45' in sys.argv:
    c.click(259, 440); c.wait(7); print('replay on:', st()); c.shot(S + 'r1.png'); s = ses('ready_check', 1, 3); put(s); c.wait(3); print('match found:', st()); c.shot(S + 'r2.png'); c.click(388, 402); c.wait(2); c.shot(S + 'r3.png')
    put(dict(ses('banning', 1, 3, new=False), id=s['id'])); c.wait(2); c.shot(S + 'r4.png'); put(dict(ses('spawning', 1, 3, new=False), id=s['id'])); c.wait(11); c.shot(S + 'r5.png'); print('after the draw:', st(), 'connect' in c.con().lower()); print(c.con()[-900:]); print(c.errors())
if 'q44' in sys.argv:
    ctl(demo=1, demodelay=5); c.click(259, 440); c.wait(1.5); c.shot(S + 'r6.png'); c.key('Escape'); c.wait(.6); c.click(482, 440); c.wait(4.2); c.shot(S + 'r7.png'); a = st(); c.wait(6); print('the second one asked for (dm2):', a, st()); c.shot(S + 'r8.png'); print([l for l in log() if 'demo' in l]); print(c.errors())
ctl(demodelay=0); put(None); c.close()
