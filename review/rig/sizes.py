"""sizes.py <port> <page> <w>x<h>...: the page at some window sizes, one picture each."""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None)
for z in sys.argv[3:]:
    w, h = map(int, z.split('x')); c = Client(f'sz{PORT}{h}', API, size=(w, h)); c.wait(5.5); c.cmd(f'qwl_go {sys.argv[2]}'); c.wait(2.5); c.shot(S + f'size-{h}.png'); print(z, c.errors()); c.close()
