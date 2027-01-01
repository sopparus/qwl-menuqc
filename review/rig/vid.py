"""vid.py <port>: vid_restart with the menu open on some pages (Q30): pictures and fonts still there after it, no errors?"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'vd{PORT}', API, size=(960, 540)); c.wait(5.5); c.cmd('qwl_go shop'); c.wait(2); c.shot(S + 'vid0.png')
c.cmd('vid_restart'); c.wait(4); print('after vid_restart: alive', c.alive(), 'frames', c.perf()); c.shot(S + 'vid1.png'); c.cmd('qwl_go home'); c.wait(2); c.shot(S + 'vid2.png')
c.cmd('vid_width 1280', 'vid_height 720', 'vid_restart'); c.wait(4); c.shot(S + 'vid3.png'); print(c.errors(), [x for x in c.text().split('\n') if 'missing' in x][:8]); c.close()
