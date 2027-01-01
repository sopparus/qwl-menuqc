"""away.py <port> <sv port> <other sv port> <a|b> [proxy port]: the way in, off and in again, against real servers (and a real qwfwd when its port's given):
a: the token's where it should be and nowhere else, your own proxy and spectator are back, nothing joins by itself once you've been in, REJOIN does;
b: the menu loaded again in the game; the match over, still on its server; another server after it."""
import os
import sys; import match as M; from match import *
SV, OT, W = sys.argv[2:5]; PX = sys.argv[5] if len(sys.argv) > 5 else ''; procs = []; bad = 0; S = os.path.expanduser('~/qwl-menuqc/run/tmp/')
if PX: procs.append(subprocess.Popen([Q/'run/qwfwd/build/qwfwd'], cwd=Q/'run/qwfwd', stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))      # (its port in qwfwd.cfg there: 30055)
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
def sv(p):
    q = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', p, '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.PIPE, stdout=open(Q/f'review/rig/sv{p}.log', 'wb'), stderr=subprocess.STDOUT); procs.append(q); return q
def users(q, p):
    n = len((Q/f'review/rig/sv{p}.log').read_bytes()); q.stdin.write(b'status\nuser 1\nuser 2\nuser 3\nuser 4\nuser 5\n'); q.stdin.flush(); time.sleep(.4); return re.sub(r'(?m)^\[[^\]]*\] ', '', (Q/f'review/rig/sv{p}.log').read_bytes()[n:].decode('latin1'))
def seen(t): return {k: (re.search('(?m)^' + k + r' +\n(\S+)', t) or [0, None])[1] for k in ('qwleague_token', 'qwl', 'name', 'prx')}
def cv(c, n):
    k = len(c.con()); c.cmd(n); e = time.time() + 6
    while time.time() < e:
        c.wait(.2); m = re.findall(r'current value is "(.*?)"', c.con()[k:])
        if m: return m[-1]
    return c.con()[k:][-200:]
def till(f, secs):
    e = time.time() + secs
    while time.time() < e:
        if f(): return True
        time.sleep(.3)
    return False
def to_match(c, **kw):
    s = ses('ready_check', 1, 3, server_port=int(SV), **kw); put(s); c.wait(1.2)
    for st in ('banning', 'active'): put(dict(ses(st, 1, 3, new=False, server_port=int(SV), **kw), id=s['id'])); c.wait(1.2)
    return s['id']
here = lambda c: c.ask(r'RIG here loaded \d state (\d)', '@here')[1]; lines = lambda c: re.findall(r'connect:.*', c.con())
try:
    a, b = sv(SV), sv(OT); time.sleep(1); put(None); c = Client(f'aw{PORT}', API, args=('+name', 'Blaze', '+spectator', '1', '+cl_proxyaddr', '10.9.8.7:30000')); c.wait(5); kw = {}
    if PX: kw = dict(my_routes=[{'key': 'px', 'label': 'Proxy', 'host': '127.0.0.1', 'port': int(PX), 'ms': 20}, {'key': 'direct', 'label': 'Direct', 'host': None, 'port': None, 'ms': 25}], my_route='px')
    i = to_match(c, **kw); ok('on the match\'s server', till(lambda: 'Blaze' in users(a, SV), 25)); u = seen(users(a, SV)); ok('with its token and qwl', u['qwleague_token'] == 'rigtoken-1' and u['qwl'] == '2', u)
    if PX: ok('through the proxy', PX in lines(c)[-1], lines(c)[-1:])
    else: ok('direct', not any('10.9.8.7' in l for l in lines(c)), lines(c)[-1:])
    ok('own proxy back', cv(c, 'cl_proxyaddr') == '10.9.8.7:30000', repr(cv(c, 'cl_proxyaddr'))); c.wait(2.5); g = c.g('been_in', 'ss_id', 'joined', 'q_state'); ok('the menu knows it\'s on it', g[0] == g[1], g)
    if W == 'a':
        c.cmd('disconnect'); c.wait(1); n = len(lines(c)); c.wait(13); ok('no reconnect by itself in 13 s', len(lines(c)) == n and here(c) == '0', here(c), lines(c)[n:])
        c.cmd('cl_proxyaddr ""', f'connect 127.0.0.1:{OT}'); ok('on another server', till(lambda: 'Blaze' in users(b, OT), 10)); u = seen(users(b, OT)); ok('that gets no token', not u['qwleague_token'] and not u['qwl'], u); ok('spectator is my own again', cv(c, 'spectator') == '1', cv(c, 'spectator')); c.cmd('cl_proxyaddr 10.9.8.7:30000')
        c.cmd('qwl_go play'); c.wait(1.8); g = c.g('join_tries', 'joined', 'q_state'); ok('the menu: off the server, the match still there', g[1] in ('0', '0.000000') and float(g[2]) == 5, g); c.shot(S + 'away-other.png')
        n = len(lines(c)); c.click(565, 524); c.wait(1.5); ok('REJOIN takes you back', len(lines(c)) > n and till(lambda: seen(users(a, SV))['qwleague_token'] == 'rigtoken-1', 10), lines(c)[n:]); ok('own proxy kept', cv(c, 'cl_proxyaddr') == '10.9.8.7:30000')
    else:
        c.cmd('menu_restart'); c.wait(5); g = c.g('joined', 'been_in', 'q_state', 'ss_id'); ok('menu reloaded in the match: knows it\'s on', float(g[0]) == 1 and g[1] == g[3], g)
        put(dict(ses('finished', 1, 3, new=False, won=(1, 1)), id=i)); c.wait(2); u = seen(users(a, SV)); ok('over but still on the server: token kept', u['qwleague_token'] == 'rigtoken-1', u); c.cmd('disconnect'); c.wait(1); c.cmd('cl_proxyaddr ""', f'connect 127.0.0.1:{OT}'); till(lambda: 'Blaze' in users(b, OT), 10); u = seen(users(b, OT)); ok('afterwards: no token left', not u['qwleague_token'] and not u['qwl'], u)
    print('errors in the menu:', c.errors() or 'none', '| rows:', lines(c)); c.close()
finally: [p.kill() for p in procs]; put(None)
print('ALL OK' if not bad else f'{bad} FAIL')
