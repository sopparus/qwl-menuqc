"""chal.py: challenged in a tournament (its toast), and a search the brain won't take while you're on HOME (its toast)."""
import os
from rig import *; import sqlite3
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); db = sqlite3.connect(Q/'run/data/menu.db', timeout=20); q = lambda s, *a: (db.execute(s, a), db.commit())[0]
me, foe = [db.execute('SELECT id FROM users WHERE username=?', (n,)).fetchone()[0] for n in ('Blaze', 'Sim_Alpha')]; now = int(time.time())
cols = [r[1] for r in db.execute('PRAGMA table_info(tournament_team_players)')]; print(cols)
row = {k: v for k, v in {'team_id': 1, 'user_id': me, 'tournament_id': 1, 'role': 'player', 'created_at': now, 'added_at': now, 'joined_at': now}.items() if k in cols}
pid = q(f"INSERT INTO tournament_team_players ({','.join(row)}) VALUES ({','.join('?' * len(row))})", *row.values()).lastrowid
cid = q("INSERT INTO tournament_challenges (fixture_id, initiator_team_id, initiator_user_id, status, scheduled_at, created_at) VALUES (1, 6, ?, 'pending', ?, ?)", foe, now + 86400 * 2, now).lastrowid
try:
    c = Client('chal', 'http://127.0.0.1:8001', size=(1600, 900)); c.wait(6); print('challenged:', c.g('to_face#0', 'to_title#0', 'to_body#0', 'to_about#0', 'to_btn#0', 'to_arg#0')); c.shot(S + 'chal-0.png')
    q('UPDATE users SET queue_ban_until=? WHERE id=?', now + 7200, me); c.cmd('qwl_go play'); c.wait(1.5); c.key('Return'); c.cmd('qwl_go home'); c.wait(5); print('refused on HOME:', c.g('scr', 'alert', 'to_face#0', 'to_title#0', 'to_body#0', 'q_state')); c.shot(S + 'chal-1.png')
    n = c.g('to_title#0'); c.cmd('qwl_go play'); c.wait(1.2); c.key('Return'); c.wait(4); print('refused on PLAY:', c.g('scr', 'alert', 'to_title#0', 'q_state')); c.shot(S + 'chal-2.png'); print('errors', c.errors() or 'none'); c.close()
finally:
    q('DELETE FROM tournament_challenges WHERE id=?', cid); q('DELETE FROM tournament_team_players WHERE rowid=?', pid); q('UPDATE users SET queue_ban_until=0 WHERE id=?', me)
