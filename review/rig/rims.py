"""rims.py <port> <WxH> <dat or -> <tag>: the same six pages, to lay one build's borders beside another's"""
import os
import sys; from rig import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); PORT = int(sys.argv[1]); w, h = map(int, sys.argv[2].split('x')); d = None if sys.argv[3] == '-' else sys.argv[3]
c = Client(f'rims{PORT}', f'http://127.0.0.1:{PORT}', size=(w, h), dat=d); c.wait(9); [c.cmd(x) for x in sys.argv[5:]]
for i, a in enumerate(('match 338 3', 'ladder . 0', 'clan 1 0', 'profile . 0', 'settings . 0', 'recent . 0')): c.cmd('qwl_go ' + a); c.wait(2.2); c.shot(S + f'rims-{sys.argv[4]}-{i}.png')
print(c.errors() or 'no errors'); c.close()
