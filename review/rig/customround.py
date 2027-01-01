"""customround.py <port> <sv port>: (with8002.sh) a Custom round by two menus: Milton's asked in (the toast's ACCEPT pressed), both seated, started by Blaze's START, both on the server by themselves; the round called off, both back in the room; the room closed"""
import os
import sys, sqlite3, threading; from http.server import HTTPServer; from match import *
SV = int(sys.argv[2]); S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); bad = 0; A8 = 'http://127.0.0.1:8002'
os.environ['QWLEAGUE_DB_PATH'] = str(Q/'run/data-monkey/menu.db'); sys.path.insert(0, str(Q/'brain/backend/api')); import dev_sim
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); db = sqlite3.connect(os.environ['QWLEAGUE_DB_PATH'], timeout=10)
db.execute("UPDATE match_sessions SET status='aborted' WHERE status NOT IN ('finished','aborted')"); db.execute("UPDATE custom_lobbies SET status='closed' WHERE status!='closed'"); db.execute('DELETE FROM match_queue'); db.execute('DELETE FROM custom_lobby_members'); db.execute("UPDATE custom_lobby_invites SET status='revoked' WHERE status='pending'"); db.execute("UPDATE users SET cooldown_until=0, queue_ban_until=0"); db.commit()
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
tok = [re.search(r'qwl_session=([^ ;\s]+)', (Q/'run'/f).read_text())[1] for f in ('session.txt', 'session2.txt')]
def api(who, method, path, body=None):
    a = json.loads(urllib.request.urlopen(urllib.request.Request(A8 + '/api/menu/call', data=json.dumps({'v': 1, 'token': tok[who], 'method': method, 'path': path, 'body': body}).encode(), headers={'Content-Type': 'application/json'})).read()); return a.get('data') if a.get('ok') else a
def till(f, secs):
    e = time.time() + secs
    while time.time() < e:
        if f(): return True
        time.sleep(.25)
    return False
dev_sim.STUB_PORT = SV; dev_sim.start_stub_agent()
sv = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.PIPE, stdout=open(Q/f'review/rig/sv{SV}.log', 'wb'), stderr=subprocess.STDOUT)
def users():
    f = Q/f'review/rig/sv{SV}.log'; n = len(f.read_bytes()); sv.stdin.write(b'status\n' + b''.join(b'user %d\n' % k for k in range(1, 9)) + b''); sv.stdin.flush(); time.sleep(.4); t = re.sub(r'(?m)^\[[^\]]*\] ', '', f.read_bytes()[n:].decode('latin1')); return dict(zip(re.findall(r'(?m)^name +\n(\S+)', t), re.findall(r'(?m)^qwleague_token +\n(\S+)', t))), t
a = b = None
try:
    a = Client(f'ca{PORT}', API, size=(1280, 720), args=('+name', 'Blaze')); b = Client(f'cb{PORT}', API, size=(1280, 720), who='session2.txt', args=('+name', 'Milton', '+cl_net_clientport', '27005')); b.wait(7)
    r = api(0, 'POST', '/api/custom', {'region': None}); (r or {}).get('lobby') or print('make:', r); l = api(0, 'GET', '/api/custom/mine')['lobby']; i = l['id']; api(0, 'PATCH', f'/api/custom/{i}', {'mode': '1on1', 'map_list': ['dm4']}); a.cmd('qwl_go custom'); a.wait(1.5); log(); a.perf(); b.perf(); t = time.time(); v = api(0, 'POST', f'/api/custom/{i}/invites', {'user_id': 3}); print('invited', round(time.time() - t, 2)); t = time.time()
    ok('the invite shows at Milton\'s', till(lambda: '|' in b.g('iv_seen'), 6), f'{time.time() - t:.1f} s', b.g('iv_seen')); print('frames since', f'{time.time() - t:.1f} s', a.perf(), b.perf()); print('\n'.join(f'{float(l.split()[0]) - t:.2f} ' + l[14:120] for l in log() if 'state' in l or 'pending' in l)); b.wait(.7); b.shot(S + 'cr-0.png')
    b.click(1056, 176); ok('ACCEPT: in the room', till(lambda: any(m['username'] == 'Milton' for m in api(0, 'GET', '/api/custom/mine')['lobby']['members']), 5)); b.wait(1.5); ok('his menu shows the room', float(b.g('cu_id')) == i, b.g('scr', 'cu_n'))
    for w, u, s in ((0, 8, 'team1'), (0, 3, 'team2')): api(w, 'POST', f'/api/custom/{i}/seat', {'user_id': u, 'seat': s})
    a.wait(4.5); a.shot(S + 'cr-1.png'); b.shot(S + 'cr-2.png'); print('in the way:', api(0, 'GET', '/api/custom/mine')['lobby']['start_blocker'])
    x, y = (int(q) for q in os.environ.get('START', '1158,138').split(','))
    if x: a.click(x, y); a.wait(1)
    st = api(0, 'GET', '/api/custom/mine')['lobby']['status']; ok('started by the button', st == 'in_round', st); st == 'in_round' or print(api(0, 'POST', f'/api/custom/{i}/start')); t = time.time()
    ok('both on the server by themselves', till(lambda: {'Blaze', 'Milton'} <= set(users()[0]), 25), f'{time.time() - t:.1f} s', users()[0]); a.wait(2); a.shot(S + 'cr-3.png'); print(a.g('ss_server', 'ss_token', 'join_sv'), re.findall(r'connect:.*', a.con())[-3:], a.con()[-300:]); print(a.g('q_state', 'been_in', 'ss_id', 'ss_custom'), b.g('q_state', 'been_in', 'ss_id', 'ss_custom'))
    print('call off:', str(api(0, 'POST', f'/api/custom/{i}/abort'))[:100]); a.wait(3); a.shot(S + 'cr-4.png'); b.shot(S + 'cr-5.png'); print('after:', a.g('q_state', 'scr', 'menu_open', 'cu_id'), b.g('q_state', 'scr', 'menu_open', 'cu_id'))
    print('close:', str(api(0, 'POST', f'/api/custom/{i}/close'))[:100]); b.wait(2.5); b.shot(S + 'cr-6.png'); ok('no errors in the menus', not a.errors() and not b.errors())
finally:
    for q in (a, b): q and q.close()
    sv.kill(); print(f'{bad} FAIL' if bad else 'ALL OK')
