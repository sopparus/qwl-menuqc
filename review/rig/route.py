"""route.py <port> <sv port>: the match's route goes through a proxy that's dead (Q22): does the player ever get onto the server?"""
import os
import sys; from match import *
SV = sys.argv[2]; q = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', SV, '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.PIPE, stdout=open(Q/'review/rig/svroute.log', 'wb'), stderr=subprocess.STDOUT)
try:
    put(None); c = Client(f'rt{PORT}', API, args=('+name', 'Blaze')); c.wait(5.5); R = dict(my_routes=[{'key': 'dead', 'label': 'Dead proxy', 'host': '127.0.0.1', 'port': 28111, 'ms': 20}, {'key': 'direct', 'label': 'Direct', 'host': None, 'port': None, 'ms': 25}], my_route='dead', server_port=int(SV))
    s = ses('ready_check', 1, 3, **R); put(s); c.wait(1.2)
    for st in ('banning', 'active'): put(dict(ses(st, 1, 3, new=False, **R), id=s['id'])); c.wait(1.2)
    print('the way:', c.g('ss_route', 'ss_route_name', 'rt_n', 'rt_mine')); t0 = time.time(); t = []
    while time.time() - t0 < 42: c.wait(1); t.append(c.ask(r'RIG here loaded \d state (\d)', '@here')[1])
    print('state a second:', ''.join(t)); print('connect lines:', re.findall(r'connect:.*', c.con())[:12]); print(c.g('q_state', 'join_tries'), c.errors()); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/route.png')); c.close()
finally: q.kill()
