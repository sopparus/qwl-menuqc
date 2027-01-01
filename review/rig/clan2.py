import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); c = Client(f'cl{PORT}', API, size=(1600, 900)); c.wait(6); c.cmd('qwl_go clan 4on4/koff 0'); c.wait(2.5); V = ('hit_now', 'hit_dn', 'hit_was', 'over_was', 'ask_what', 'ask_name', 'ask_id', 'over_t0', 'ui_t')
print('before', c.g(*V)); c.move(361, 586) if hasattr(c, 'move') else None; c.wait(.6); print('above', c.g(*V)); c.click(361, 586)
for _ in range(4): print('click', c.g(*V)); c.wait(.15)
print(c.perf(), c.errors()); c.close()
