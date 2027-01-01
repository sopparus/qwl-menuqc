"""dm.py <port> [shot | <friend's chat button x,y on Blaze's> <the same on Milton's>]: (with8002.sh) two menus talk: a message each way, read, unread told, as pressed and typed"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); bad = 0
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
def typ(c, t): [c.key('space' if ch == ' ' else ch) for ch in t]
a = Client(f'da{PORT}', API, size=(1280, 720)); b = Client(f'db{PORT}', API, size=(1280, 720), who='session2.txt'); a.wait(8)
for n, c in (('a', a), ('b', b)): c.cmd('qwl_go home . 0 friends'); c.wait(2); c.shot(S + f'dm-{n}0.png')
if sys.argv[2] == 'shot': a.close(); b.close(); sys.exit()
A, B = [tuple(map(int, v.split(','))) for v in sys.argv[2:4]]
b.click(*B, hold=.2); b.wait(1.2); typ(b, 'hej hej'); b.key('Return'); b.wait(1); b.shot(S + 'dm-b1.png'); a.wait(1.5); ok('unread at Blaze\'s', float(a.g('ch_unread')[0] if a.g('ch_unread')[0] != '?' else 1) > 0, a.g('cp_n')); a.shot(S + 'dm-a1.png')
a.click(*A, hold=.2); a.wait(1.2); a.shot(S + 'dm-a2.png'); typ(a, 'hi'); a.key('Return'); a.wait(1); a.shot(S + 'dm-a3.png'); b.wait(1.5); b.shot(S + 'dm-b2.png')
print('sent:', [l.split(None, 1)[1][:80] for l in log() if 'chat/dm' in l]); print('errors:', a.errors(), b.errors()); print('fields missing:', a.nokeys()); a.close(); b.close()
