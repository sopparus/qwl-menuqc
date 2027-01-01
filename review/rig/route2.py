import sys; from match import *
put(None); c = Client(f'rt{PORT}', API, args=('+name', 'Blaze')); c.wait(5.5); R = dict(my_routes=[{'key': 'dead', 'label': 'Dead proxy', 'host': '127.0.0.1', 'port': 28111, 'ms': 20}, {'key': 'direct', 'label': 'Direct', 'host': None, 'port': None, 'ms': 25}], my_route='dead', server_port=28997)
s = ses('ready_check', 1, 3, **R); put(s); c.wait(1.2); put(dict(ses('banning', 1, 3, new=False, **R), id=s['id'])); c.wait(1.2); put(dict(ses('active', 1, 3, new=False, **R), id=s['id'])); t0 = time.time(); was = None
while time.time() - t0 < 12:
    c.cmd('cl_proxyaddr'); c.wait(.1); v = re.findall(r'cl_proxyaddr : .*\n\s+current value is "(.*)"', c.con())[-1:] or re.findall(r'"cl_proxyaddr" is "(.*)"', c.con())[-1:]; g = c.g('ss_route', 'joined', 'q_state', 'proxy_was')
    if (v, g) != was: was = (v, g); print(f'{time.time() - t0:5.1f}', v, g, flush=True)
print(re.findall(r'.*onnect.*', c.con())[-6:]); print(re.findall(r'.*prox.*', c.con())[-6:]); c.close()
