"""prof.py <port> [menu.dat]: which of the module's functions the closed menu runs, in statements a frame."""
import os
import sys; dat = sys.argv[2] if len(sys.argv) > 2 else None; import match as M; from match import *
import gzip
put(None); c = Client(f'pf{PORT}', API, fps=2000, dat=dat, env={'QWL_RIG_LOOP': '50'}); (c.B/'qw/a.mvd').write_bytes(gzip.open(Q/'review/rig/demos/a.mvd.gz').read())
c.wait(4.5); c.cmd('playdemo a.mvd'); c.wait(3); c.key('Escape'); c.wait(3); c.ask('RIG prof total', '@prof'); c.perf(); c.wait(6); c.cmd('@prof'); f = c.perf(); c.wait(.5)
t = c.text(); i = t.rindex('RIG prof total'); T, N = map(int, re.match(r'RIG prof total (\d+) draws (\d+)', t[i:]).groups()); print(f'{T / N:.0f} statements a frame, {f[4]*1000:.0f} us')
for m in re.finditer(r'RIG prof (\d+) FN (\d+)', t[i:]): print(f'{int(m[1]) / N:9.1f} {100 * int(m[1]) / T:5.1f} %  {c.fn(int(m[2]))}')
c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pf.png')); c.close()
