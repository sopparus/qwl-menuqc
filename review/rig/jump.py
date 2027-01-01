"""jump.py <port> <demo.mvd.gz> <seconds>...: the engine's own demo_jump, nothing of the menu's in it: where it lands"""
import sys, gzip; from match import *
c = Client(f'ju{PORT}', API); D_ = c.B/'qw/jt.mvd'; D_.write_bytes(gzip.open(sys.argv[2]).read()); c.wait(4); c.cmd('playdemo jt.mvd'); c.wait(6)
def dt():
    n = len(c.con()); c.cmd('echo DT $demotime'); t = time.time()
    while time.time() - t < 20:
        m = re.findall(r'DT (\S+)', c.con()[n:])
        if m: return float(m[-1]), time.time() - t
        time.sleep(.02)
    return None, 20
print('start', dt())
for s in sys.argv[3:]:
    t0 = time.time(); c.cmd(f'demo_jump {s}'); a = dt(); w = time.time() - t0; b = dt(); print(f'demo_jump {s}: after {w:.2f} s of real time the clock says {a[0]} -> {a[0]-float(s):+.2f} s off;  {time.time()-t0:.2f} s: {b[0]}', flush=True); c.wait(2); print('   2 s later', dt()[0])
print([l for l in c.text().split('\n') if 'RIG active' in l or 'RIG demostart' in l]); c.close()
