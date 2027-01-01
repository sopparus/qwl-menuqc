#!/usr/bin/env bash
# all.sh [flow]...: every flow, three at a time, each lane with an API, a database, ports and a screen of its own (LANES=1: one
# after another, on the API that's running); a line each, the logs in run/all-*.log, the pictures in run/shots/all-*/
cd ~/qwl-menuqc; source run/env.sh; N=${LANES:-3}; P=(); I=0; export QWL_DAT=$PWD/run/all-menu.dat; cp menu/menu.dat $QWL_DAT      # (the build as it was at the start, for all of them)
flow() { local L=$1 n=$2; shift 2; rm -f run/shots/e2e${L#0}-*.png; LANE=$L E2E_PASS=$(cat run/pass.txt) timeout 200 python3 tools/e2e.py "$@" > run/all-$n.log 2>&1
 mkdir -p run/shots/all-$n; for f in run/shots/e2e${L#0}-*.png; do [ -e "$f" ] && mv "$f" "run/shots/all-$n/e2e-${f#*e2e${L#0}-}"; done
 echo "$n: $(grep -c ' OK' run/all-$n.log) ok, $(grep -c 'FAIL\|Traceback' run/all-$n.log) failed, $(tail -1 run/all-$n.log | cut -c1-80)"; }
lane() { local L=$1 A=; shift
 if [ $L != 0 ]; then mkdir -p run/data-lane$L/demos; export QWLEAGUE_DB_PATH=$QWL/run/data-lane$L/menu.db QWLEAGUE_DEMOS_DIR=$QWL/run/data-lane$L/demos QWLEAGUE_API=http://127.0.0.1:$((8010 + L)); export QWLEAGUE_PUBLIC_URL=$QWLEAGUE_API
  rm -f run/data-lane$L/menu.db*; python3 -c "import sqlite3; a = sqlite3.connect('run/data/menu.db'); b = sqlite3.connect('run/data-lane$L/menu.db'); a.backup(b)"
  (cd brain/backend/api && exec $PY -m uvicorn main:app --host 127.0.0.1 --port $((8010 + L)) > $QWL/run/api-lane$L.log 2>&1) & A=$!
  for i in $(seq 60); do curl -s -m 1 -o /dev/null $QWLEAGUE_API/api/regions && break; sleep .5; done; fi
 while [ $# -gt 0 ]; do flow $L $1; shift; done; [ -n "$A" ] && kill $A; }
while read -r n a; do [ $# -gt 0 ] && [[ " $* " != *" $n "* ]] && continue; P[$((I % N))]+="$n $a|"; I=$((I + 1)); done <<L
potg 1on1 potg
late 1on1 potg 27
plain 1on1
warm 2on2 warm
2on2 2on2
rejoin 4on4 rejoin
decline 1on1 decline
missed 1on1 missed
pass 1on1 pass
L
for L in ${!P[@]}; do IFS='|' read -ra F <<< "${P[$L]}"; lane $L "${F[@]}" & done; wait
