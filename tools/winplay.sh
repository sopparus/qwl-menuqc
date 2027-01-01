#!/usr/bin/env bash
# winplay.sh [--no-client] : the whole thing for a Windows client against a dev server of its own. A brain (port 8003) on a copy of
# the test data, the site (5173), the real agent and real KTX matches, bots in the made-up opponents' places. Apart from the rig:
# no lock. Starts C:\qwl-test\ezquake-qwltest.exe and stops it all when that's closed. No client module from the server: the agent turns it off, as on the real ones.
cd ~/qwl-menuqc; Q=$PWD; D=$Q/run/devsrv; W=${QWLTEST:-/mnt/c/qwl-test}; PY=$HOME/qwleague/backend/api/.venv/bin/python; IP=$(hostname -I | awk '{print $1}'); pids=()
exec 9> $D/lock; flock -n 9 || { echo "Already running. Close the other window first."; read -rt 8; exit 1; }
stop() { trap - EXIT INT TERM HUP; echo; echo "Stopping the test server..."; for p in "${pids[@]}"; do kill -TERM -- -$p 2>/dev/null; done; sleep 2; pkill -f "$D/nquakesv/ezquakesv" 2>/dev/null; for p in "${pids[@]}"; do kill -KILL -- -$p 2>/dev/null; done; }; trap stop EXIT; trap 'exit 1' INT TERM HUP
go() { local log=$1; shift; setsid "$@" > $D/logs/$log.log 2>&1 < /dev/null 9>&- & pids+=($!); }
up() { for i in $(seq 80); do curl -s -m 1 -o /dev/null "$1" && return 0; sleep .5; done; echo "FAIL: $2 didn't start, see $D/logs/$3.log"; exit 1; }
python3 -c "import sqlite3; c = sqlite3.connect('$D/data/menu.db'); c.execute(\"UPDATE match_sessions SET status='aborted' WHERE status NOT IN ('finished','aborted')\"); c.execute('DELETE FROM match_queue'); c.commit()"      # (what was left from last time)
export QWLEAGUE_DB_PATH=$D/data/menu.db QWLEAGUE_DEMOS_DIR=$D/data/demos QWLEAGUE_DEV_MODE=1 QWLEAGUE_DEV_OPEN_LOGIN=1 QWLEAGUE_MATCHMAKING_DISABLED= QWLEAGUE_PUBLIC_URL=http://127.0.0.1:5173 QWLEAGUE_API=http://127.0.0.1:8003 PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 NQUAKESV=$D/nquakesv
echo "Starting the test server..."
go api env -C brain/backend/api PYTHONPATH=$Q/tools $PY -m uvicorn devapi:app --host 127.0.0.1 --port 8003
up http://127.0.0.1:8003/api/regions "The API" api
go agent env -C $D AGENT_SECRET=devsecret AGENT_LISTEN=127.0.0.1:7777 AGENT_PORT_RANGE=28510-28529 MVDSV_BASEDIR=$D/nquakesv KTX_GAMEDIR=ktx LOG_DIR=$D/logs/match QTV_MODE=off BRAIN_INGEST_URL=http://127.0.0.1:8003 INGEST_RELAY_LISTEN=127.0.0.1:7778 $D/bin/qwrumble-agent
go site env -C brain/frontend QWL_API_PORT=8003 QWL_LOCAL_MAP_ART=1 node $Q/tools/site.mjs 5173
go ping python3 -c "
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1); s.bind(('$IP', 30000))
while True:
    try: m, a = s.recvfrom(999); s.sendto(b'l' if m.strip(b'\xff')[:1] == b'k' else b'\xff\xff\xff\xffn\\\\hostname\\\\here\\\\maxclients\\\\8\n', a)
    except OSError: pass"
sleep 1; go sim env -C brain/backend/api $PY dev_sim.py --fill --agent http://127.0.0.1:7777 --api http://127.0.0.1:8003 --timelimit ${MINUTES:-2}
sleep 2.5; python3 - "$D/data/menu.db" "$IP" <<'P'
import sqlite3, sys, time
c = sqlite3.connect(sys.argv[1], timeout=10); who = "(SELECT id FROM users WHERE username LIKE 'Sim_%')"      # (the made-up ones: near, and rated as you)
c.execute(f"DELETE FROM user_ratings WHERE user_id IN {who} OR user_id=(SELECT id FROM users WHERE username='Blaze')"); c.execute(f"UPDATE users SET pref_continent='eu' WHERE id IN {who} OR username='Blaze'")
c.execute(f"INSERT OR REPLACE INTO user_server_pings (user_id, region, median_ms, replies, probes, measured_at) SELECT id, 'se', 12, 3, 3, ? FROM users WHERE id IN {who}", (int(time.time()),))
n = c.execute("UPDATE agents SET public_host=? WHERE region='se'", (sys.argv[2],)).rowcount; c.commit(); print('Match server:', sys.argv[2] if n else 'MISSING, see run/devsrv/logs/sim.log')
P
up http://127.0.0.1:5173/ "The site" site
cat <<T

  Ready. Sign in in the menu as  Blaze  with the password  quake123
  (or pick the code, and sign in the same way at http://127.0.0.1:5173 )

  Then search 1on1 on PLAY. The opponents are bots, a map is ${MINUTES:-2} minutes.
  Close Quake when you're done, and the test server stops too.

T
if [ "$1" = --no-client ]; then go wait sleep infinity; wait $!; else E=ezquake-qwltest.exe; T=/mnt/c/Windows/System32/tasklist.exe; (cd $W && exec 9>&-; ./$E -nohome -condebug +pr_enable_uriget 1 +qwl_api http://127.0.0.1:8003 +togglemenu); sleep 1; while [ -z "$QWLTEST" ] && $T /FI "IMAGENAME eq $E" 2>/dev/null | grep -q "$E"; do sleep 2; done; fi
