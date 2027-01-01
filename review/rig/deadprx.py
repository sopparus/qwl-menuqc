"""deadprx.py <port> <sv port>: the route's proxy answers nothing: in by the direct way after 10 s, as niQQe's client"""
import sys; sys.argv += ['28999', 'x'] if len(sys.argv) < 4 else []; from match import *
SV = sys.argv[2]; q = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', SV, '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.PIPE, stdout=open(Q/f'review/rig/sv{SV}.log', 'wb'), stderr=subprocess.STDOUT)
try:
    put(None); c = Client(f'dp{PORT}', API, args=('+name', 'Blaze')); c.wait(5); R = dict(my_routes=[{'key': 'dead', 'label': 'Dead proxy', 'host': '127.0.0.1', 'port': 28111, 'ms': 20}, {'key': 'direct', 'label': 'Direct', 'host': None, 'port': None, 'ms': 25}], my_route='dead', server_port=int(SV))
    s = ses('ready_check', 1, 3, **R); put(s); c.wait(1.2)
    for st in ('banning', 'active'): put(dict(ses(st, 1, 3, new=False, **R), id=s['id'])); c.wait(1.2)
    t0 = None; e = time.time() + 45
    while time.time() < e and 'entered the game' not in c.con():
        l = re.findall(r'connect:.*', c.con()); t0 = t0 or (l and time.time()); c.wait(.25)
    print('in' if 'entered the game' in c.con() else 'NOT in', f'{time.time() - (t0 or 0):.1f} s after the first try', re.findall(r'connect:.*', c.con()), c.g('join_tries', 'been_in'), c.errors()); c.close()
finally: q.kill(); put(None)
