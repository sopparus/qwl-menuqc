"""offfuzz.py <port>: the offer to raise your max ping, spoiled every way, while really in the queue (8001): no script errors, nothing silly shown, and a search that goes on"""
import os
import sqlite3; from match import *
db = sqlite3.connect(Q/'run/data/menu.db', timeout=10); now = int(time.time()); db.execute('update user_server_pings set measured_at=? where user_id=8', (now,)); db.execute('update users set cooldown_until=0, queue_ban_until=0 where id=8'); db.commit()
def give(d): urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps(d).encode())).read()
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); G = {'cap_ms': 45, 'region': 'uk', 'city': 'London', 'mode': '4on4', 'others': 7, 'lobby': 8, 'text': '7 players are waiting for 4on4. Allow London (45 ms) for your next match?'}
X = 'A' * 900; A = {'real': (G, 1), 'empty answer': ({}, 0), 'error 500': (None, 0), 'offer null': ({'offer': None}, 0), 'list': ([1, 2], 0), 'text': ('hello', 0), 'offer is text': ({'offer': 'hello'}, 0), 'offer is a list': ({'offer': [G]}, 0), 'only max': ({'cap_ms': 45}, 1), 'max as text': (dict(G, cap_ms='45'), None), 'max -1': (dict(G, cap_ms=-1), 0), 'max 1e30': (dict(G, cap_ms=1e30), 0),
     'player 900 of 8': (dict(G, others=900), 1), 'lobby 1e9': (dict(G, lobby=1e9), 1), 'unknown server': (dict(G, region='zz9', city='', others=-4), 1), 'evil server': (dict(G, region='";quit;"', city='^1x\n";quit'), 1), 'long words': (dict(G, city=X, mode=X, text=X + ' ' + 'ord ' * 300), 1), 'types': ({'cap_ms': 45, 'region': [], 'city': {}, 'mode': 7, 'others': 'x', 'lobby': None, 'text': False}, 1)}
c = Client(f'oz{PORT}', API, size=(1280, 720)); c.wait(5); bad = 0
for k, (o, up) in A.items():
    if sys.argv[2:] and k not in sys.argv[2:]: continue
    if k in ('empty answer', 'error 500', 'offer null', 'list', 'text', 'offer is text', 'offer is a list'): d = o
    else: d = {'offer': o}
    give({'GET /api/queue/cap-offer': d}); c.cmd('qwl_go play'); c.wait(.5); e = time.time() + 9
    while time.time() < e and float(c.g('q_state')) != 1: c.key('Return'); [c.wait(.3) for i in range(14) if float(c.g('q_state')) != 1]
    c.wait(1.6); q, u, err = c.g('q_state'), float(c.g('of_up')), c.errors(); v = float(q) == 1 and (up is None or u == up) and not err; bad += not v; print('OK  ' if v else 'FAIL ', k, 'queue', q, 'up', u, err or '', flush=True); c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/oz-{len(k)}-{k[:4].strip()}.png')) if u else None
    give({}); c.cmd('qwl_go home', 'menu_restart') if u else c.cmd('qwl_go play'); c.wait(1.2 if u else .3); urllib.request.urlopen(urllib.request.Request(API + '/api/menu/call', data=json.dumps({'v': 1, 'token': re.search(r'qwl_session=([^ ;\s]+)', (Q/'run/session.txt').read_text())[1], 'method': 'POST', 'path': '/api/queue/leave', 'body': {}}).encode(), headers={'Content-Type': 'application/json'})).read(); c.wait(1.2)
print('alive', c.alive(), 'errors in all', bad); c.close()
