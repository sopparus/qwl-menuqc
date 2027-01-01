"""refused.py <port>: which of the menu's settings the client refuses in silence (developer 1 says so), and whether a console command from the menu gets through."""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'rf{PORT}', API, size=(1600, 900)); c.wait(5.5); c.cmd('developer 1', 'qwl_go settings 1'); c.wait(1.5); c.shot(S + 'voice0.png')
c.cmd('qwl_go settings all 7'); c.wait(1.5); c.shot(S + 'voice0.png')
for a in sys.argv[2:]: x, y = a.split(','); c.click(int(x), int(y)); c.wait(.6)
c.shot(S + 'voice1.png'); print('refused:', re.findall(r'cvar_set (\S+) refused', c.con())); print(c.errors()); c.close()
