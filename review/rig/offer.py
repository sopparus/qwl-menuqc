"""offer.py <port>: a real raise of your max ping (the API on 8003, production's servers made up): Blaze's max is 38, London is 38.2 away and the only server the other one plays on"""
import os
import sys, sqlite3, httpx, pingsrv; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); UP = 'http://127.0.0.1:8003'; db = sqlite3.connect(Q/'run/data-servers/menu.db', timeout=10); now = int(time.time())
def sql(q, *a): r = db.execute(q, a).fetchall(); db.commit(); return r
def ok(what, v, more=''): print('OK ' if v else 'FAIL', what, more, flush=True)
def login(n):
    c = httpx.Client(base_url=UP, timeout=30); c.post(f'/api/dev/login?username={n}').raise_for_status(); c.headers['X-CSRF-Token'] = c.cookies.get('qwl_csrf') or ''; return c
b = login('Sim_Alpha'); bid = b.get('/api/me').json()['id']; print('Sim_Alpha', bid)
sql("update users set cooldown_until = 0, queue_ban_until = 0"); sql("update users set allowed_regions='', blocked_regions='', ping_cap_ms=38, pref_continent='eu' where id=8"); sql("update users set allowed_regions='', blocked_regions='', ping_cap_ms=40, pref_continent='eu' where id=?", bid)
sql('delete from user_server_pings where user_id=?', bid); sql("insert into user_server_pings values(?,'uk',12,9,9,?)", bid, now); sql('update user_server_pings set measured_at=? where user_id=8', now); sql('delete from match_queue where user_id in (8, ?)', bid)
def give(d): urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps(d).encode())).read()
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read()
c = Client(f'of{PORT}', API, size=(1600, 900)); c.wait(5); c.cmd('qwl_go play'); c.wait(1.5); V = ('q_state', 'of_up', 'of_cap', 'of_region', 'of_others', 'of_lobby', 'of_saved')
def until(f, secs, what):
    t = time.time()
    while time.time() - t < secs:
        if f(): ok(what, 1, f'{time.time() - t:.1f} s'); return 1
        c.wait(.15)
    ok(what, 0, c.g(*V)); return 0
row = lambda: sql("select status, ping_cap_override, ping_cap_region from match_queue where user_id=8 and status='waiting'")
def search(): c.key('Return'); return until(lambda: float(c.g('q_state')) == 1 and row(), 12, 'in the queue')
join = lambda: b.post('/api/queue/join', json={'modes': ['1on1']}); leave = lambda: b.post('/api/queue/leave', json={})
print('fresh', b.get('/api/pings/fresh?continent=eu').text); search(); r = join(); print('  the other:', r.status_code, r.text[:120]); up = lambda: float(c.g('of_up')) == 1; gone = lambda: float(c.g('of_up')) == 0
until(up, 15, 'the question came'); print('  ', dict(zip(V, c.g(*V)))); c.wait(.6); c.shot(S + 'of-r1.png'); c.key('Return'); c.key('Escape'); c.wait(.4); ok('keys do not answer it', up() and float(c.g('q_state')) == 1)
leave(); until(gone, 15, 'the other left: the question was taken back'); join(); until(up, 15, 'the question came again'); c.wait(.6); k = os.environ.get('SAY', 'allow')
if k == 'decline': c.click(703, 601); until(gone, 3, 'NO: gone'); c.wait(1.5); ok('still in the queue, nothing raised', float(c.g('q_state')) == 1 and row() == [('waiting', None, None)], row()); leave(); c.wait(6); join(); c.wait(8); ok('does not ask again', gone())
if k == 'late':      # the answer to one that has gone (the brain hasn't told yet): it says no
    b.post('/api/queue/leave', json={}); sql("update match_queue set status='idle' where user_id=8"); c.click(908, 601); c.wait(.5); c.shot(S + 'of-r2.png'); c.wait(1); c.shot(S + 'of-r3.png'); print('  ', dict(zip(V, c.g(*V))), c.g('send_err'), [l[18:120] for l in log() if 'cap-offer' in l]); until(gone, 5, 'gone')
if k == 'allow': c.click(908, 601); until(gone, 3, 'YES: gone'); until(lambda: float(c.g('q_state')) >= 2, 15, 'match found'); print('  ', sql('select region, status from match_sessions order by id desc limit 1')); c.shot(S + 'of-r2.png')
ok('saved max ping untouched', sql('select ping_cap_ms from users where id=8') == [(38,)]); leave(); print('errors in the menu:', c.errors()); c.close()
sid = sql("select id from match_sessions where status not in ('completed','aborted','cancelled') order by id desc limit 1")
if k == 'allow' and sid: print('turned down:', b.post(f'/api/session/{sid[0][0]}/decline', json={}).status_code)
