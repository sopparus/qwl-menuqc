"""ingame.py: what the menu costs with it closed, in the game (a demo playing): CPU in m_draw and in the web answers, per frame; signed in, in a match and out of one."""
import os
import sys; import match as M; from match import *
import shutil, gzip
def go(what, s=None, dat=None, unload=False, signed=True):
    put(s); c = Client(f'ig{PORT}', API, fps=2000, env={'QWL_RIG_LOOP': '200'}, dat=dat, signed=signed, size=(960, 540)); shutil.copy(Q/'review/rig/demos/a.mvd.gz', c.B/'qw/a.mvd.gz'); (c.B/'qw/a.mvd').write_bytes(gzip.open(Q/'review/rig/demos/a.mvd.gz').read())
    c.wait(4.5); c.cmd('playdemo a.mvd'); c.wait(4); print(c.ask(r'RIG here (.*)', '@here')[1]); c.key('Escape'); c.wait(1.5); print(c.ask(r'RIG here (.*)', '@here')[1])
    for k in range(2): c.perf(); c.wait(5); f = c.perf(); print(f'{what:28} m_draw {f[4]*1000:7.1f} us/frame (max {f[5]:.2f} ms), web {f[1]*1000:5.1f} us (max {f[2]:.2f} ms), {f[3]/5/200:.0f} fps', c.errors() or '', flush=True)
    c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/ig-{what.replace(" ", "_")}.png')); c.close()
if 'a' in sys.argv: go('signed in no match')
if 'b' in sys.argv: go('in a match', ses('active', 4, 3))
