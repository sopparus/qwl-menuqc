"""lat.py <port>: (with8002.sh) from an invite sent to its being asked after by the menu, one client"""
import sys, sqlite3; from match import *
A8 = 'http://127.0.0.1:8002'; urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); db = sqlite3.connect(Q/'run/data-monkey/menu.db', timeout=10)
db.execute("UPDATE custom_lobbies SET status='closed' WHERE status!='closed'"); db.execute('DELETE FROM custom_lobby_members'); db.execute("UPDATE custom_lobby_invites SET status='revoked' WHERE status='pending'"); db.commit()
tok = [re.search(r'qwl_session=([^ ;\s]+)', (Q/'run'/f).read_text())[1] for f in ('session.txt', 'session2.txt')]
def api(who, method, path, body=None):
    a = json.loads(urllib.request.urlopen(urllib.request.Request(A8 + '/api/menu/call', data=json.dumps({'v': 1, 'token': tok[who], 'method': method, 'path': path, 'body': body}).encode(), headers={'Content-Type': 'application/json'})).read()); return a.get('data') if a.get('ok') else a
b = Client(f'cb{PORT}', API, size=(960, 540), who='session2.txt'); b.wait(8); made = api(0, 'POST', '/api/custom', {'region': None}); print('the room:', str(made)[:160], flush=True); i = api(0, 'GET', '/api/custom/mine')['lobby']['id']
for k in range(3):
    b.wait(2.5); log(); b.perf(); t = time.time(); v = api(0, 'POST', f'/api/custom/{i}/invites', {'user_id': 3}); b.wait(4); p = b.perf(); print('frames', p); print([f'{float(l.split()[0]) - t:.2f} ' + l[14:100] for l in log() if l.strip()], flush=True)
    iv = api(1, 'GET', '/api/custom/invites/pending')['items'][0]['id']; api(0, 'DELETE', f'/api/custom/{i}/invites/{iv}')
api(0, 'POST', f'/api/custom/{i}/close'); b.close()
