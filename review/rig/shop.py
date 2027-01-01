"""shop.py <port>: what the menu does when a thing sent gets no answer (Q31), and the settings pages' values (Q37)."""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'sh{PORT}', API, size=(1600, 900)); c.wait(6)
print('fov and others in the client:'); [c.cmd(x) for x in ('fov', 'gl_gamma', 'volume', 'vid_vsync')]; c.wait(.4); print(re.findall(r'(\w+) : default value is.*\n\s+current value is "(.*)"', c.con())[-4:])
c.cmd('menu_advanced 1')
for i, k in enumerate(('1.1', '1.5', '5', '4')): c.cmd(f'qwl_go settings all {k}'); c.wait(1.6); c.shot(S + f'set{i}.png')
c.close()
