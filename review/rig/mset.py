"""mset.py <port> <out.png> <WxH> [page] [cmd]...: SET UP's MATCHMAKING (or a page) with production's servers (the API on 8003 behind the proxy)"""
import sys, pingsrv; from match import *
on, TG = pingsrv.start(PORT); W_, H_ = map(int, sys.argv[3].split('x'))
def give(d): urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps(d).encode())).read()
give({'GET /api/pings/targets*': TG, 'POST /api/pings': {'stored': 3}}); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read()
c = Client(f'ms{PORT}', API, size=(W_, H_)); c.wait(6); c.cmd('qwl_go ' + (sys.argv[4] if len(sys.argv) > 4 else 'setup . 6')); c.wait(float(os.environ.get('SECS', 7)))
for i, a in enumerate(sys.argv[5:]):
    k, _, v = a.partition(':')
    if k == 'click': c.click(*map(int, v.split(',')))
    elif k == 'drag': x, y, x2, y2 = map(int, v.split(',')); c.drag(x, y, x2, y2)
    elif k == 'move': c.move(*map(int, v.split(',')))
    elif k == 'wait': c.wait(float(v))
    elif k == 'shot': c.shot(v)
    elif k == 'g': print(v, c.g(*v.split(',')), flush=True)
    else: c.cmd(a)
    c.wait(.4)
c.shot(sys.argv[2]); print('errors:', c.errors() or 'none'); print('perf', c.perf()); c.close()
