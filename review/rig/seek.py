"""seek.py <port>: the replay's own clock against the demo's, over a few jumps"""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); ctl(demo=1); c = Client(f'sk{PORT}', API, dat=os.environ.get('DAT')); c.wait(5); c.cmd('qwl_go match 282 0'); c.wait(3); c.click(259, 440); c.wait(7)
def show(w):
    n = len(c.con()); c.cmd('echo DT $demotime'); c.wait(.2); m = re.findall(r'DT (\S+)', c.con()[n:]); print(f'{w:34} the clock of the demo {m}  rp_cur/rp_seeking/rp_off/rp_a', c.g('rp_cur', 'rp_seeking', 'rp_off', 'rp_a', 'rp_speed'), flush=True)
show('start'); n0 = len(c.con())
for k in ('l', 'l', 'l', 'j'):
    c.key(k); c.wait(.4); show(f'{k}: 0.4 s'); c.wait(1.2); show('   1.6 s'); c.wait(3.5); show('   5 s')
t = time.time(); c.cmd('demo_jump 300'); c.wait(1); show('demo_jump 300, 1 s'); c.wait(4); show('   5 s'); c.wait(4); show('   9 s')
print(c.con()[n0:][-600:]); print(c.errors()); c.close()
