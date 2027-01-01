"""lateon.py <port> <custom|started>: custom: a Custom game's round comes (no vote seen): its server's joined by itself; started: the match was on as the client started: its room with REJOIN, not joined till that's pressed"""
import os
import sys; from match import *
W = sys.argv[2]; S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); V = ('q_state', 'scr', 'drawn_t0', 'joined', 'join_shut', 'start_id', 'menu_open', 'alert'); put(None); lines = lambda c: re.findall(r'connect:.*', c.con())
if W == 'started': s = ses('active', 1, 3); put(s)
c = Client(f'lo{PORT}', API, args=('+name', 'Blaze')); c.wait(6)
if W == 'custom':
    s = ses('spawning', 1, 3, custom_lobby_id=77); put(s); c.wait(2); print('the server starts:', dict(zip(V, c.g(*V))), lines(c)); c.shot(S + 'late-custom-1.png'); put(dict(ses('active', 1, 3, new=False, custom_lobby_id=77), id=s['id'])); t = time.time()
    while time.time() - t < 12 and not lines(c): c.wait(.2)
    print(f'connected {time.time() - t:.1f} s after the server was up:', lines(c)[:2], dict(zip(V, c.g(*V)))); c.wait(1); c.shot(S + 'late-custom-2.png')
else:
    print('started midway:', dict(zip(V, c.g(*V))), lines(c)); c.shot(S + 'late-started-1.png'); c.wait(9); print('9 s later:', lines(c)); c.click(565, 524); c.wait(1.5); print('REJOIN:', lines(c), dict(zip(V, c.g(*V))))
    c.wait(33); print('no server answers, 35 s later:', len(lines(c)), dict(zip(V, c.g(*V)))); c.shot(S + 'late-started-2.png')
print(c.errors() or 'no errors'); put(None); c.close()
