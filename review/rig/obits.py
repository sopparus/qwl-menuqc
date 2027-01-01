"""obits.py <port> <demo.mvd.gz> <name> <from-to>...: who the named player kills in the demo's own seconds (from its start), to check the site's times"""
import sys, gzip; from match import *
c = Client(f'ob{PORT}', API); (c.B/'qw/jt.mvd').write_bytes(gzip.open(sys.argv[2]).read()); c.wait(4); c.cmd('playdemo jt.mvd'); c.wait(6)
plain = lambda s: ''.join(chr(ord(x) & 127) for x in s)
def dt():
    n = len(c.con()); c.cmd('echo DT $demotime'); t = time.time()
    while time.time() - t < 10:
        m = re.findall(r'DT (\S+)', c.con()[n:])
        if m: return float(m[-1])
        time.sleep(.01)
c.cmd('demo_jump 0'); c.wait(1); base = None
for l in c.text().split('\n'):
    m = re.search(r'RIG active demotime (\S+)', l)
    if m: base = float(m[1]); break
print('zero', base)
for w in sys.argv[4:]:
    a, b = (int(x) for x in w.split('-')); c.cmd(f'demo_jump {a}'); c.wait(.4); n = len(c.con()); out = []
    while True:
        t = dt(); s = c.con(); new = plain(s[n:]); n = len(s)
        for l in new.split('\n'):
            if sys.argv[3].lower() in l.lower() and re.search(r"'s |rides|gibbed|eats|was|accepts|chewed|shaft|batteries|rocket", l) and 'dead:' not in l: out.append((round(t - base, 1), l.strip()[:70]))
        if t - base > b: break
        time.sleep(.15)
    print(w); [print('   ', x) for x in out]
c.close()
