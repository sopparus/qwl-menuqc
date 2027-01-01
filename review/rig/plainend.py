"""plainend.py <port> qp|place|done: a match's end with no rating to show: Quick Play, a placement match, the last of them. SUMMARY pictured, and what follows it"""
import os
import sys; from match import *
import subprocess; W = sys.argv[2]; SV = 28940 + PORT % 10; sv = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'run/sv', stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'pe{PORT}', API, size=(1280, 720)); c.wait(6)
urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps({'/api/matches/282': {'placement_complete': W == 'done'}}).encode())).read()
def end(st, **k):
    s = ses(st, 4, 1, **k); s['quick_play'] = W == 'qp'; s['server_port'] = SV
    for p in s['players']: p['ranked'] = W == 'qp' or p['username'] != 'Blaze'
    return s
s = end('active'); put(s); e = time.time() + 30
while time.time() < e and '4' not in c.ask(r'RIG here (.*)', '@here')[1]: c.wait(.5)
print('on the server', c.ask(r'RIG here (.*)', '@here')[1], c.g('q_state')); c.wait(4); f = dict(end('finished', new=False, won=(1,)), id=s['id']); put(f); e = time.time() + 25
ph = lambda: float(c.g('af_ph')[0]) if c.g('q_state')[0] == '6' else -1
while time.time() < e and ph() < 2:
    was = ph()
    if was >= 0: c.key('Return'); [c.wait(.25) for i in range(16) if ph() == was]
    else: c.wait(.4)
print(W, 'phase', c.g('af_ph', 'ss_qp', 'su_done')); c.wait(3); print('su_done', c.g('su_done', 'su_q')); c.shot(S + f'plain-{W}.png'); c.key('Return'); c.wait(3); print('then', c.g('af_ph', 'q_state')); c.shot(S + f'plain-{W}-2.png'); print(c.errors() or 'no errors'); put(None); c.close(); sv.kill()
