"""minimised.py <port>: the client minimised (its flag set: no m_draw), the match going on without it: does it get there?"""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); log(); c = Client(f'mn{PORT}', API); c.wait(5.5)
state = lambda: c.ask(r'RIG here (.*)', '@here')[1]
def con(n0): return [l for l in c.con()[n0:].split('\n') if re.search(r'(?i)connect|trying|no response|token|setinfo', l)]
c.cmd('@min 1'); c.wait(.5); c.perf(); a = ses('ready_check', 1, 3); n0 = len(c.con()); t0 = time.time(); put(a); c.wait(2.5); f = c.perf(); print('minimised: m_draw frames', f[3], state())
print('  requests after 2.5 s:', [l.split(' ', 1)[1][:90] for l in log() if l][-4:])
put(dict(ses('banning', 1, 3, new=False), id=a['id'])); c.wait(1); put(dict(ses('spawning', 1, 3, new=False), id=a['id'])); c.wait(1); put(dict(ses('active', 1, 3, new=False), id=a['id'])); c.wait(16)
print('server up for 16 s, still minimised:', state(), con(n0)); c.cmd('@min 0'); c.wait(1); c.shot(S + 'mn1.png'); c.wait(6); print('6 s after restoring:', state(), con(n0)); c.shot(S + 'mn2.png')
print('every request since:', [l for l in log() if l]); print(c.con()[n0:][-1500:]); print(c.errors()); c.close()
