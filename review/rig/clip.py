"""clip.py <port> <offset> <start> <x,y of the clip's play button>: a clip that starts well into a demo with a countdown before it"""
import os
import sys, json; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); off, st0 = float(sys.argv[2]), int(sys.argv[3]); put(None); ctl(demo=1)
ctl_ = lambda o: urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps(o).encode())).read()
ctl_({r'GET /api/clips': {'start_seconds': st0, 'end_seconds': st0 + 20}, r'GET /api/matches/\d+$': {'demo_offset': off}}); c = Client(f'kl{PORT}', API); c.wait(5); c.cmd('qwl_go clips 0'); c.wait(3); c.shot(S + 'kl0.png')
V = ('rp_st', 'rp_a', 'rp_off', 'rp_cur', 'rp_err'); n0 = len(c.con())
if len(sys.argv) > 4:
    x, y = (int(q) for q in sys.argv[4].split(',')); c.click(x, y); t = time.time()
    for w in (3, 5, 8, 14): c.wait(w); n = len(c.con()); c.cmd('echo DT $demotime'); c.wait(.2); print(f'{time.time()-t:4.0f} s after the click', dict(zip(V, c.g(*V))), 'the demo\'s clock', re.findall(r'DT (\S+)', c.con()[n:]), flush=True); c.shot(S + f'kl{w}.png')
    print('Usage:', c.con()[n0:].count('Usage: demo_jump'), 'times')
print(c.errors()); c.close()
