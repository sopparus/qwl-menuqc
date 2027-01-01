"""look.py <port> <w>x<h> <page line>...: a picture of each page line (what follows qwl_go), look-<n>.png in the scratchpad."""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); w, h = map(int, sys.argv[2].split('x')); c = Client(f'lk{PORT}', API, size=(w, h)); c.wait(5.5)
for i, l in enumerate(sys.argv[3:]): c.cmd('qwl_go ' + l); c.wait(2.2); c.shot(S + f'look-{i}.png'); print(l, c.errors())
print([x[:110] for x in log() if 'clan' in x or ' 4' in x[14:22]][:12]); c.cov(); c.close()
