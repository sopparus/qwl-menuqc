"""realclip.py <port> <x,y of the clip>: a clip of the real site, its demo from the real host"""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); ctl(prod=1); put(None); import json; urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps({r'GET /api/matches/7206$': {'hub_demo_download_url': f'http://127.0.0.1:{PORT}/_demo/7206.mvd.gz', **json.loads(os.environ.get('PATCH', '{}'))}, **json.loads(os.environ.get('PATCH2', '{}'))}).encode())).read(); c = Client(f'rc{PORT}', API, size=(1600, 900), env={'https_proxy': ''}, dat=os.environ.get('DAT')); c.wait(6); c.cmd('qwl_go clips 0'); c.wait(4); V = ('rp_st', 'rp_title', 'rp_pov', 'rp_a', 'rp_b', 'rp_off', 'rp_cur', 'rp_err')
[os.remove(q) for q in __import__('glob').glob(S + 'rc*.png')]; x, y = (int(q) for q in sys.argv[2].split(',')); c.click(x, y); t = time.time()
for w in (5, 3, 3, 4, 14): c.wait(w); n = len(c.con()); c.cmd('echo DT $demotime'); c.wait(.2); print(f'{time.time()-t:4.0f} s', dict(zip(V, c.g(*V))), 'the demo\'s clock', re.findall(r'DT (\S+)', c.con()[n:]), flush=True); c.shot(S + f'rc{int(time.time()-t)}.png')
print('Usage:', c.con().count('Usage: demo_jump')); print(c.con()[-700:]); print([l for l in c.con().split('\n') if 'track' in l.lower()][-6:]); print(c.errors()); c.close()
