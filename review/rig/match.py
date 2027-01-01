"""match.py <port> <scenario>...: the menu told of matches the local brain never made (proxy.py on that port gives them). A line a scenario."""
import sys, json, time, copy, urllib.request, pathlib, os; sys.path.insert(0, str(pathlib.Path(__file__).parent)); from rig import *
PORT = int(sys.argv[1]); API = f'http://127.0.0.1:{PORT}'; T = json.load(open(Q/'review/rig/session-finished.json'))['data']['session']
def put(s): urllib.request.urlopen(urllib.request.Request(API + '/_session', data=json.dumps(s).encode()), timeout=5).read()
def ctl(**k): urllib.request.urlopen(API + '/_ctl?' + '&'.join(f'{a}={b}' for a, b in k.items()), timeout=5).read()
def log(): return urllib.request.urlopen(API + '/_log', timeout=5).read().decode().split('\n')
_id = [5000]
def ses(status, side=1, bestof=3, new=True, extra=0, won=(), maps=None, **kw):
    if new: _id[0] += 1
    s = copy.deepcopy(T); n = side * 2 + extra; now = time.time(); P = s['players']; s['players'] = []
    for i in range(n):
        p = copy.deepcopy(P[i > 0]); p.update(user_id=8 if i == 0 else 100 + i, username='Blaze' if i == 0 else f'Player_{i}', team=1 + (i % 2), is_captain=i < 2, ready=status != 'ready_check' or i == 1, avatar_id=f'avatar-{i+3}'); s['players'].append(p)
    pool = ['dm2', 'dm4', 'dm6', 'aerowalk', 'ztndm3', 'bravado', 'skull', 'e1m2', 'dm3', 'schloss', 'phantombase', 'cmt4']; maps = maps if maps is not None else (pool[:bestof] if status in ('spawning', 'active', 'finished') else [])
    s.update(id=_id[0], status=status, bestof=bestof, mode={1: '1on1', 2: '2on2', 4: '4on4'}.get(side, '4on4'), recorded_match_id=282 if status == 'finished' else None, my_votes=[], server_host='127.0.0.1' if status in ('spawning', 'active', 'finished') else None, server_port=28998, my_match_token='rigtoken-1', my_elo_delta=14 if status == 'finished' else None,
        ready_deadline_at=now + 60, vote_deadline_at=now + 45, series_index=len(won), series_maps=[{'map_index': i, 'map': m, 'picked_by_id': None, 'winner_team': won[i] if i < len(won) else None, 'forfeit': False, 't1_frags': 30 if i < len(won) else None, 't2_frags': 18 if i < len(won) else None, 'match_id': 282 if i < len(won) else None} for i, m in enumerate(maps)])
    if 'created_at' in s: s['created_at'] = now
    s['current_ban_started_at'] = now if status == 'banning' else None
    s.pop('ready_deadline_in', None); s.pop('vote_deadline_in', None); s.update(kw); return s
def flow(c, side=1, bestof=3, extra=0, what='', secs=2.2, picture=False):      # found, the vote, the draw, on to the game, a map done, over
    out = []
    a = ses('ready_check', side, bestof, extra=extra); i = a['id']
    for st, kw in (('ready_check', {}), ('banning', {}), ('spawning', {}), ('active', {}), ('active', {'_open': 1}), ('active', {'won': (1,)}), ('active', {'won': (1, 2)}), ('finished', {'won': (1, 2, 1)}), ('aborted', {'my_end_title': 'Match called off', 'my_end_body': 'x' * 300})):
        op = kw.pop('_open', 0); put(dict(ses(st, side, bestof, new=False, extra=extra, **kw), id=i)); op and c.cmd('disconnect', 'qwl_go play'); c.wait(secs + (6 if st == 'spawning' else 0))
        if picture: c.shot(Q/f'review/rig/pic-{what or c.name}-{st}{len(kw.get("won", ()))}{"o" if op else ""}.png')
        for e in c.errors(): out.append((st + ''.join(map(str, kw.get('won', ()))), *e)); c.cmd('menu_restart'); c.wait(2.5)
        if not c.alive(): out.append((st, 'THE CLIENT DIED', repr(c.text()[-200:]))); break
    put(None); c.wait(.3); return out
if __name__ == '__main__':
    def start():
        put(None); log(); c = Client(f'match{PORT}', API); end = time.time() + 40
        while time.time() < end and not any('/api/menu/state' in l for l in log()): time.sleep(.3)
        c.wait(2.5); c.cmd('qwl_go home'); c.wait(1); return c
    c = start()
    try:
        for w in sys.argv[2:]:
            k = dict(x.split('=') for x in w.split(',')); r = flow(c, int(k.get('side', 1)), int(k.get('bo', 3)), int(k.get('extra', 0)), w.replace(',', '_'), picture='pic' in k)
            print(w, '->', r or 'no errors', flush=True)
            if c.p.poll() is not None: c.close(); c = start()
    finally: put(None); c.close()
