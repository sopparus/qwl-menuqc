"""devapi.py: the brain as it is, for tools/winplay.sh, but a match server's bots are told as the made-up players whose places they have
(a bot has no token, so the brain wouldn't know whose frags they are). uvicorn devapi:app, from brain/backend/api."""
import json, os, sqlite3, sys; sys.path.insert(0, os.getcwd())
from main import app
from app.routers import ingest
_record = ingest._record_match
def record(data, raw):
    if isinstance(data, dict) and any(isinstance(p, dict) and p.get('bot') for p in data.get('players') or []):
        c = sqlite3.connect(os.environ['QWLEAGUE_DB_PATH'], timeout=10)
        free = c.execute("SELECT s.team, s.match_token, u.username FROM session_players s JOIN users u ON u.id = s.user_id WHERE s.session_id = ? AND u.username LIKE 'Sim_%'", (int(data.get('match_id') or 0),)).fetchall(); c.close()
        for p in data['players']:
            if not p.get('bot'): continue
            mine = next((f for f in free if f[0] == {'red': 1, 'blue': 2}.get(p.get('team'))), None)
            if mine: free.remove(mine); p['login'], p['name'] = mine[1], mine[2]; p.pop('bot')
        raw = json.dumps(data) if isinstance(raw, str) else json.dumps(data).encode() if isinstance(raw, bytes) else raw
    return _record(data, raw)
ingest._record_match = record
