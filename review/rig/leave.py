"""leave.py <port> <sv port> <other sv port>: onto a real server by the match; then away from it: does it come back by itself, and what does another server get to see?"""
import sys; import match as M; from match import *
SV, OT = sys.argv[2:4]; procs = []
def sv(p):
    q = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', p, '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.PIPE, stdout=open(Q/f'review/rig/sv{p}.log', 'wb'), stderr=subprocess.STDOUT); procs.append(q); return q
def users(q, p):
    n = len((Q/f'review/rig/sv{p}.log').read_bytes()); q.stdin.write(b'status\nuser 1\nuser 2\nuser 3\n'); q.stdin.flush(); time.sleep(.5); return (Q/f'review/rig/sv{p}.log').read_bytes()[n:].decode('latin1')
def seen(t): return {k: (re.search(k + r'\s+(\S+)', t) or [0, None])[1] for k in ('qwleague_token', 'qwl', 'name')}
try:
    a, b = sv(SV), sv(OT); time.sleep(1.5); put(None); c = Client(f'lv{PORT}', API, args=('+name', 'Blaze')); c.wait(5.5); s = ses('ready_check', 1, 3); put(s); c.wait(1.5); put(dict(ses('banning', 1, 3, new=False), id=s['id'])); c.wait(1.5); put(dict(ses('active', 1, 3, new=False), id=s['id'], server_port=int(SV)))
    for k in range(40):
        c.wait(.5)
        if 'Blaze' in users(a, SV): break
    print(f'connected after {k/2:.0f} s', seen(users(a, SV)), c.g('q_state', 'joined', 'join_tries'))
    c.wait(4); n0 = len(c.con()); c.cmd('disconnect'); t = []
    for k in range(24): c.wait(.5); t.append(c.ask(r'RIG here loaded \d state (\d)', '@here')[1])
    print('after disconnect, 12 s:', ''.join(t), 'connect lines:', c.con()[n0:].count('connect'), c.g('q_state', 'joined', 'join_tries'))
    c.cmd('disconnect'); c.wait(1); c.cmd(f'connect 127.0.0.1:{OT}'); c.wait(5); print('ANOTHER server sees:', seen(users(b, OT))); print('the menu:', c.g('q_state', 'joined', 'join_tries')); c.wait(8); print('8 s later, still on the other?', 'Blaze' in users(b, OT), 'on the match\'s?', 'Blaze' in users(a, SV))
    put(dict(ses('finished', 1, 3, new=False, won=(1, 1)), id=s['id'])); c.wait(3); print('with the match over the other server sees:', seen(users(b, OT))); print(c.errors()); c.close()
finally: [p.kill() for p in procs]
