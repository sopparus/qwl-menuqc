"""pings.py <port> <a|b|c>: when the menu measures pings, and what it says of them; the servers three of our own on this machine"""
import os
import sys, socket, threading; from match import *
NET = f'127.{int(sys.argv[1]) % 250 + 1}.{int(sys.argv[1]) // 250}.'      # (several of these at once: each its own servers)
DELAY = {NET + '2': .020, NET + '3': .035}; on = [True]
def serve(ip, port):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1); s.bind((ip, port))
    while True:
        d, a = s.recvfrom(2048)
        if on[0] and d[:1] and d.strip(b'\xff')[:1] == b'k': threading.Timer(DELAY[ip], s.sendto, (b'l', a)).start()
        elif on[0] and d[4:10] == b'status': threading.Timer(DELAY[ip], s.sendto, (b'\xff\xff\xff\xffn\\maxclients\\8\\map\\dm4\\hostname\\test ' + ip.encode() + b'\n', a)).start()
for ip in DELAY:
    for port in (28501, 30000): threading.Thread(target=serve, args=(ip, port), daemon=True).start()
def give(d): urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps(d).encode())).read()
def sent(): return [(n.split('?')[0], b, t) for t, n, b in json.loads(urllib.request.urlopen(API + '/_sent').read())]
TG = {'targets': [{'region': r, 'host': r + '.test', 'port': 30000, 'city': r, 'ip': ip} for r, ip in (('se', NET + '2'), ('dk', NET + '3'), ('fi', NET + '4'))], 'proxies': [{'proxy_id': 7, 'host': 'p.test', 'port': 30000, 'label': 'p', 'ip': NET + '3'}]}
G = {'GET /api/pings/targets*': TG, 'POST /api/pings': {'stored': 3}, 'GET /api/pings/fresh*': {'fresh': False, 'best_ms': None}, 'POST /api/queue/join': {}, 'POST /api/queue/leave': {}}
give(G); put(None)
def client(size=(960, 540)):      # its own list of servers: a file of ours, nobody on the net is asked
    import subprocess
    B = Q/f'run/base-ui/pi{PORT}'; B.mkdir(parents=True, exist_ok=True); subprocess.run(['rsync', '-a', '--delete', str(Q/'run/base-menu')+'/', str(B)+'/'], check=True)
    (B/'ezquake/sb').mkdir(parents=True, exist_ok=True); (B/'ezquake/sb/sources.txt').write_text('file "ours" "ours.txt"\n')
    for d in ('ezquake/sb', 'ezquake', 'qw'): (B/d/'ours.txt').write_text(''.join(f'{NET}{k}:28501\n' for k in (2, 3, 4)))
    return Client(f'pi{PORT}', API, size=size, base=B)
def ok(what, v, more=''): print('OK ' if v else 'FAIL', what, more, flush=True)
V = ('ping_phase', 'ping_join', 'q_state', 'queued')
def until(c, f, secs):
    end = time.time() + secs
    while time.time() < end:
        if f(): return True
        c.wait(.1)
def search(c):      # the menu just started: PLAY, and in the queue at once
    c.cmd('menu_restart'); c.wait(2.2); sent(); c.cmd('qwl_go play'); c.wait(.25); c.key('Return'); c.wait(.25)
c = client((1600, 900) if sys.argv[2] == 'f' else (960, 540)); c.wait(5.5); c.cmd('sb_sourcemark ours'); c.wait(.5); A = sys.argv[2]
if A == 'a':
    c.cmd('qwl_go home'); c.wait(2.5); s = sent(); ok('the start page measures nothing', not s, s)
    c.perf(); c.cmd('qwl_go play'); t0 = time.time(); got = []
    until(c, lambda: got.extend(sent()) or any(n == 'POST /api/pings' for n, b, t in got), 26); print('   after', round(time.time() - t0, 1), 's', [(n, b) for n, b, t in got]); print('   longest frame', c.perf())
    c.wait(4); s = [x for x in sent() if x[0] != 'GET /api/pings/fresh']; ok('does not measure again', not s, s); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pi-a.png'))
    c.key('Return'); t0 = time.time(); until(c, lambda: got.extend(sent()) or any('join' in n for n, b, t in got), 5); ok('the queue at once with fresh figures', any('join' in n for n, b, t in got), round(time.time() - t0, 2))
if A == 'b':
    search(c); print('  ', dict(zip(V, c.g(*V)))); c.wait(1); v = c.g('ping_join', 'q_state'); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pi-b.png')); ok('waits for the measuring, shows in the queue', [float(x) for x in v][0] == 1 and float(v[1]) > 0, v)
    got = []; until(c, lambda: got.extend(sent()) or any('join' in n for n, b, t in got), 26); n = [x[0] for x in got if 'fresh' not in x[0]]; ok('measured, saved, then queued', n[-1:] == ['POST /api/queue/join'] and n.count('POST /api/pings') == 1 and n.count('POST /api/queue/join') == 1, n)
    search(c); c.cmd('+attack') if 0 else None; x = c.g('ping_join'); c.click(565, 524, hold=.2); c.wait(.5); y = c.g('ping_join', 'q_state'); got = []; until(c, lambda: got.extend(sent()) and 0, 14); ok('stopped: never queued', float(x) == 1 and [float(k) for k in y] == [0, 0] and not any('join' in n for n, b, t in got), (x, y, [n for n, b, t in got]))
if A == 'c':
    c.wait(4); on[0] = False; search(c); got = []; until(c, lambda: got.extend(sent()) or any('fresh' in n for n, b, t in got), 30); c.wait(.8); v = c.g('q_state', 'queued', 'ping_error', 'alert'); ok('nobody answers: said, not queued', float(v[0]) == 0 and not any('join' in n for n, b, t in got) and 'UDP' in v[2], (v, got)); c.cmd('qwl_go play'); c.wait(1); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pi-c.png'))
    G['GET /api/pings/fresh*'] = {'fresh': False, 'best_ms': 21}; give(G); search(c); got = []; until(c, lambda: got.extend(sent()) or any('join' in n for n, b, t in got), 30); ok('an older figure exists: queued anyway', any('join' in n for n, b, t in got), [n for n, b, t in got])
if A == 'd':
    search(c); c.cmd('@min 1'); t0 = time.time(); got = []; until(c, lambda: got.extend(sent()) or any('join' in n for n, b, t in got), 40); ok('minimised: queued anyway', any('join' in n for n, b, t in got), (round(time.time() - t0, 1), [n for n, b, t in got])); c.cmd('@min 0'); c.wait(1)
    a = ses('active', 1, 3); put(a); c.cmd('menu_restart'); c.wait(2.5); sent(); c.cmd('qwl_go play'); c.wait(3); s = sent(); ok('in a match: does not measure', not s, s); put(None)
if A == 'e':      # the file isn't where the client looks: its whole list then
    c.cmd('gamedir other'); c.wait(1); search(c); t0 = time.time(); got = []; until(c, lambda: got.extend(sent()) or any('join' in n for n, b, t in got), 26); ok('the fallback: queued anyway', any('join' in n for n, b, t in got), (round(time.time() - t0, 1), c.g('ping_whole'), [n for n, b, t in got]))
if A == 'f':      # pictures at the size it's drawn for
    on[0] = False; search(c); c.wait(1.5); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pi-f1.png')); c.wait(6); c.move(1100, 915); c.wait(1); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pi-f2.png'))
print('errors in the menu:', c.errors()); c.close()
