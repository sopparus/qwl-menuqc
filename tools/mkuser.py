"""mkuser.py: in the local test database, a sign-in for Milton (run/session2.txt, for ui.py: apart from the flows' Blaze) and a password for Blaze (run/pass.txt)."""
import sqlite3, pathlib, secrets, hashlib, time, sys
Q = pathlib.Path.home()/'qwl-menuqc'; sys.path.insert(0, str(Q/'brain/backend/api'))
from app.security import hash_pw
c = sqlite3.connect(Q/'run/data/menu.db'); t = secrets.token_urlsafe(32); now = int(time.time())
c.execute("INSERT INTO auth_sessions (token_hash, csrf, user_id, created_at, last_seen, expires_at) VALUES (?,?,3,?,?,?)", (hashlib.sha256(t.encode()).hexdigest(), secrets.token_urlsafe(16), now, now, now+86400*30))
p = 'local' + secrets.token_hex(4); h, s = hash_pw(p); c.execute("UPDATE users SET pw_hash=?, pw_salt=? WHERE username='Blaze'", (h, s)); c.execute("UPDATE users SET pref_continent=(SELECT pref_continent FROM users WHERE username='Blaze') WHERE id=3"); c.commit()
(Q/'run/session2.txt').write_text(f'qwl_session={t}\n'); (Q/'run/pass.txt').write_text(p)
