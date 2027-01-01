#!/usr/bin/env bash
# play.sh [1on1|2on2|4on4] : try the menu yourself. The local brain, a local server, made-up opponents and the client in a
# window; the opponents queue 20 s after the start, so search in that mode by then. Close the client and all of it stops.
mode=${1:-1on1}; cd ~/qwl-menuqc; mkdir -p run/homes/play; pids=()
stop() { for p in "${pids[@]}"; do kill -- -$p 2>/dev/null; done; }; trap stop EXIT
go() { local log=$1; shift; setsid "$@" > run/shots/play-$log.log 2>&1 < /dev/null & pids+=($!); }
curl -s -o /dev/null 127.0.0.1:8001/api/config || { go api bash run/api.sh; for i in $(seq 40); do curl -s -o /dev/null 127.0.0.1:8001/api/config && break; sleep .5; done; }
python3 - <<'P'
import sqlite3, time, pathlib
db = sqlite3.connect(pathlib.Path.home()/'qwl-menuqc/run/data/menu.db'); who = "(SELECT id FROM users WHERE username LIKE 'Sim_%' OR username='Blaze')"
db.execute("UPDATE match_sessions SET status='aborted' WHERE status NOT IN ('finished','aborted')"); db.execute('DELETE FROM match_queue')
db.execute(f"DELETE FROM user_ratings WHERE user_id IN {who}"); db.execute(f"UPDATE users SET cooldown_until=0, queue_ban_until=0, pref_continent='eu' WHERE id IN {who}")
db.execute(f"INSERT OR REPLACE INTO user_server_pings (user_id, region, median_ms, replies, probes, measured_at) SELECT id, 'se', 12, 3, 3, ? FROM users WHERE id IN {who}", (int(time.time()),)); db.commit()
P
(cd run/sv; exec setsid ./mvdsv -basedir . -game ktx -port 28999 -mem 64 +sv_progtype 1 +map dm4 < <(exec sleep 7200)) > run/shots/play-sv.log 2>&1 &
sleep 1; svp=$(pgrep -f 'mvdsv -basedir . -game ktx -port 28999' | head -1); [ -n "$svp" ] && pids+=($svp)
go sim env QWLEAGUE_DEV_MODE=1 QWLEAGUE_DB_PATH=$HOME/qwl-menuqc/run/data/menu.db bash -c "sleep 20; cd brain/backend/api; exec ~/qwleague/backend/api/.venv/bin/python dev_sim.py Blaze --mode $mode --api http://127.0.0.1:8001 --manual --live 40"
HOME=$PWD/run/homes/play ${CLIENT_WRAP:-} ${ENG:-ezquake-master}/build/ezquake-linux-x86_64 -basedir $PWD/run/base-menu -window -width 1600 -height 900 -conwidth 640 +cl_maxfps_menu 144 +name Blaze +pr_enable_uriget 1 +qwl_api http://127.0.0.1:8001 +togglemenu
