"""duo.py <port>: two players' menus on the same API: a chat both ways, seen as a toast and in the panel. (The proxy's match held off for both.)"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); a = Client(f'da{PORT}', API, size=(1280, 720)); b = Client(f'db{PORT}', API, size=(1280, 720), who='session2.txt'); a.wait(8)
typ = lambda c, t: [c.key('space' if ch == ' ' else ch) for ch in t]
print(a.g('me_name', 'me_id'), b.g('me_name', 'me_id')); b.cmd('qwl_go home . 0 friends'); b.wait(2); b.click(1222, 210); b.wait(1); typ(b, 'tja blaze'); b.key('Return'); b.wait(1.5); b.shot(S + 'duo-0.png'); a.shot(S + 'duo-1.png')
print('toast at Blaze\'s:', a.g('to_n', 'cp_n')); a.key('Escape'); a.cmd('qwl_go home . 0 friends'); a.wait(2); a.click(1222, 210); a.wait(1); typ(a, 'hej hej'); a.key('Return'); a.wait(1.5); a.shot(S + 'duo-2.png'); b.wait(.5); b.shot(S + 'duo-3.png')
print([l[8:110] for l in log() if 'chat' in l]); print(a.errors(), b.errors()); a.close(); b.close()
