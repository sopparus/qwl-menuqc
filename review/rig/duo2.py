import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); a = Client(f'da{PORT}', API, size=(960, 540)); b = Client(f'db{PORT}', API, size=(1280, 720), who='session2.txt'); a.wait(8)
b.cmd('qwl_go home . 0 friends'); b.wait(2.5); V = ('ch_peer', 'over', 'hit_now', 'fr_arm', 'side_t0', 'ui_t', 'fld_on'); print('before', b.g(*V))
for x, y in ((1222, 210), (1222, 210), (1228, 214)): b.click(x, y); print('click', x, y, end=' '); [print(b.g(*V)) or b.wait(.25) for _ in range(3)]
b.shot(S + 'duo-9.png'); print(b.errors()); a.close(); b.close()
