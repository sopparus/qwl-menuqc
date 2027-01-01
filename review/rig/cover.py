"""cover.py <port> <what>: a match found while something's over the menu (a replay, a clip still on its way, the friends panel, a key waited for, SET UP's preview): READY shows, and the way on goes by itself"""
import os
import sys; import match as M; from match import *
W = sys.argv[2]; S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); ctl(demo=1); c = Client(f'cv{PORT}', API, args=('+name', 'Blaze')); c.wait(5); V = ('rp_st', 'over', 'su_wait', 'pv_on', 'q_state', 'scr', 'rm_open', 'menu_open')
if W == 'replay': c.cmd('qwl_go match 282 0'); c.wait(3); c.click(259, 440); c.wait(6)
if W == 'fetch': ctl(demo=1, demodelay=20); c.cmd('qwl_go match 282 0'); c.wait(3); c.click(259, 440); c.wait(1.5)
if W == 'friends': c.cmd('qwl_go home . 0 friends'); c.wait(1.5)
if W == 'preview': c.cmd('qwl_go setup . 2'); c.wait(1.2); c.click(800, 300); c.wait(4)
print(W, 'before:', dict(zip(V, c.g(*V))), c.ask(r'RIG here (.*)', '@here')[1]); c.shot(S + f'cover-{W}-0.png')
s = ses('ready_check', 1, 3); put(s); c.wait(2.5); g = dict(zip(V, c.g(*V))); print('found:', g, c.ask(r'RIG here (.*)', '@here')[1]); c.shot(S + f'cover-{W}-1.png')
n = len(log()); c.click(482, 450); c.wait(1.2); print('READY sent:', any('ready' in l for l in log()))
put(dict(ses('banning', 1, 3, new=False), id=s['id'])); c.wait(1.5); put(dict(ses('active', 1, 3, new=False), id=s['id'])); e = time.time() + 16
while time.time() < e and '127.0.0.1:28998' not in c.con(): c.wait(.3)
print('connects:', '127.0.0.1:28998' in c.con(), dict(zip(V, c.g(*V))), 'errors:', c.errors() or 'none'); ctl(demodelay=0); put(None); c.close()
