"""ban.py <port>: (with.sh <port> http://127.0.0.1:8003 ban.py) an email and password whose account is banned, with a long reason: the sign-in page's error over several lines"""
import os
import sys, sqlite3; from match import *
sys.path.insert(0, str(Q/'brain/backend/api')); from app.security import hash_pw
db = sqlite3.connect(Q/'run/data-servers/menu.db', timeout=10); h, s = hash_pw('hemligt123')
db.execute("UPDATE users SET email='ban@example.com', email_verified=1, pw_hash=?, pw_salt=?, banned=1, ban_reason=? WHERE id=5", (h, s, 'Playing under a second account while the first one was suspended. Write to us on Discord if you think this is wrong.')); db.commit()
def typ(t):
    for ch in t: c.key({'@': 'at', '.': 'period'}.get(ch, ch))
c = Client(f'bn{PORT}', API, size=(1280, 720), signed=False); c.wait(5); c.cmd('qwl_go signin'); c.wait(2.5)
typ('peppe'); c.key('Tab'); typ('hemligt123'); c.key('Return'); c.wait(3); print(c.g('si_state', 'si_error', 'si_more'), c.errors()); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/ban.png'))
c.click(642, 371); c.wait(2); print('after DISCORD:', c.g('si_state', 'si_error', 'si_more', 'si_code')); c.close(); db.execute('UPDATE users SET banned=0, ban_reason=NULL WHERE id=5'); db.commit()
