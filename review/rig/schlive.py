"""schlive.py <proxy port>: SCHEDULE with a tournament game and a practice on now, made up (the proxy gives them)."""
import os
import sys, json, copy; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); tok = re.search(r'qwl_session=([^ ;\s]+)', (Q/'run/session.txt').read_text())[1]
def call(path): return json.loads(urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:8001/api/menu/call', data=json.dumps({'v': 1, 'token': tok, 'method': 'GET', 'path': path, 'body': None, 'local': time.strftime('%Y-%m-%d %H:%M:%S')}).encode(), headers={'Content-Type': 'application/json'})).read())['data']
import sqlite3; db = sqlite3.connect(Q/'run/data/menu.db'); db.execute("UPDATE tournament_challenges SET status='accepted', scheduled_at=? WHERE id=2", (int(time.time()) + 4 * 86400,)); db.commit()      # (the seeded game: the API calls it off once its day has gone by)
up = call('/api/upcoming'); off = next(x for x in up['items'] if x['type'] == 'official'); now = time.time(); L = time.localtime(now - 1300); on = time.strftime('%Y-%m-%d %H:%M ', L) + str(L.tm_wday)
def live(x, **k): x = copy.deepcopy(x); x.update(status='live', scheduled_at=int(now - 1300), scheduled_at_in=-1300, scheduled_at_on=on, **k); return x
def game(i, mode, score, maps, idx, st, cur, **k):
    mk = lambda t: [{'user_id': 100*t + j, 'username': f'P{t}{j}', 'team': t, 'avatar_id': None, 'elo': 1500, 'ranked': True, 'frags': 10 + j * t, 'country': 'SE'} for j in range(4)]
    return {'id': i, 'mode': mode, 'region': 'eu', 'status': 'active', 'started_at': int(now - 1300), 'started_at_in': -1300, 'bestof': 5, 'series_format': 'bestof', 'series_score': score, 'current_map': cur, 'current_map_index': idx, 'live_status': st, 'maps': maps, 'team1': mk(1), 'team2': mk(2), 'qtv_host': 'qtv.example', 'qtv_port': 28000, 'qtv_stream_id': 1, 'tournament_fixture_id': None, 'prac_id': None, **k}
m = lambda n, w: {'map': n, 'winner_team': w, 'result_t1_frags': 200 if w == 1 else 150, 'result_t2_frags': 180, 'match_id': None}
ahead = copy.deepcopy(off); ahead['casters'] = [{'user_id': 9, 'username': 'Hangtime'}]
items = [live(off, casters=[]), {**live(off, casters=[]), 'type': 'prac', 'prac_id': 77, 'fixture_id': None, 'mode': '4on4', 'bestof': 3}, ahead]
games = [game(901, '4on4', [2, 1], [m('dm2', 1), m('e1m2', 2), m('dm3', 1), m('schloss', None)], 3, '7 min left', 'schloss', tournament_fixture_id=off['fixture_id']), game(902, '4on4', [0, 1], [m('dm2', 2), m('e1m2', None)], 1, None, 'e1m2', prac_id=77)]
urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps({'GET /api/upcoming': {'items': items}, 'GET /api/active-games': {'items': games}}).encode())).read()
c = Client(f'db{PORT}', API, size=(1600, 900)); c.wait(6); c.cmd('qwl_go schedule'); c.wait(3); c.shot(S + 'sch-0.png'); c.cmd('qwl_go schedule 2'); c.click(1390, 640); c.wait(.6); c.shot(S + 'sch-1.png'); print('errors', c.errors() or 'none'); c.close()
