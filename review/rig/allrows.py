"""allrows.py <port> <tab> [<tab>...]: SETTINGS' rows of those tabs, as many as there are, each stepped once by its own name as the menu does it (OptStep through a click's way is in voiceset.py): lists kind, name, value"""
import os
import sys; from match import *
put(None); c = Client(f'ar{PORT}', API, size=(1600, 900)); c.wait(5)
for tab in sys.argv[2:]:
    c.cmd(f'qwl_go settings all {tab}'); c.wait(1.5); n = int(float(c.g('op_n'))); r = [(c.g(f'op_k#{i}') or '').strip("'") for i in range(n)]; v = [(c.g(f'op_var#{i}') or '').strip("'") for i in range(n)]; print('tab', tab, 'rows', n, flush=True); print(' '.join(f'{a}:{b}' for a, b in zip(r, v)))
    c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/ar-{tab}.png'))
c.close()
