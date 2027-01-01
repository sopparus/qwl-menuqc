"""invite.py <proxy port>: Blaze asks Milton into his custom room, and challenges come: what does Milton's menu say?"""
import os
import sys, json; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read()
tok = [re.search(r'qwl_session=([^ ;\s]+)', (Q/'run'/f).read_text())[1] for f in ('session.txt', 'session2.txt')]
def api(who, method, path, body=None):      # as the player's menu would
    a = json.loads(urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:8002/api/menu/call', data=json.dumps({'v': 1, 'token': tok[who], 'method': method, 'path': path, 'body': body}).encode(), headers={'Content-Type': 'application/json'})).read()); return a.get('data') if a.get('ok') else a
b = Client(f'db{PORT}', API, size=(1280, 720), who='session2.txt'); b.wait(7)
V = ('to_n', 'to_left#0', 'to_left#1', 'to_left#2', 'to_title#0', 'to_title#1', 'to_title#2'); T = lambda: b.g(*V)
print('before', T()); c = api(0, 'POST', '/api/custom', {'region': None}); print('room', str(c)[:160]); m = api(0, 'GET', '/api/custom/mine'); l = (m.get('lobby') or m) if isinstance(m, dict) else {}; lid = l.get('id'); print('id', lid)
print('invite', str(api(0, 'POST', f'/api/custom/{lid}/invites', {'user_id': 3}))[:200]); b.wait(5); print('after 5 s', T(), 'page', b.g('scr')); b.shot(S + 'inv-0.png'); print('waiting says the server', str(api(1, 'GET', '/api/custom/invites/pending'))[:300])
b.cmd('qwl_go custom'); b.wait(4); b.shot(S + 'inv-1.png'); print([x for x in b.errors()]); print('close', str(api(0, 'POST', f'/api/custom/{lid}/close'))[:120]); b.close()
