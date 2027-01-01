#!/usr/bin/env bash
# monkey.sh <secs> <seed>...: an API of its own on a copy of the database (port 8002), then the seeds two at a time
source ~/qwl-menuqc/run/env.sh; export QWLEAGUE_DB_PATH=$QWL/run/data-monkey/menu.db QWLEAGUE_PUBLIC_URL=http://127.0.0.1:8002 QWLEAGUE_API=http://127.0.0.1:8002
(cd ~/qwl-menuqc/brain/backend/api && exec $PY -m uvicorn main:app --host 127.0.0.1 --port 8002 > ~/qwl-menuqc/run/api-monkey.log 2>&1) & A=$!; S=$1; shift; cd ~/qwl-menuqc/review/rig
for i in $(seq 40); do curl -s -m 1 -o /dev/null http://127.0.0.1:8002/api/regions && break; sleep .5; done
n=0; for s in "$@"; do (python3 proxy.py $((8200+s)) http://127.0.0.1:8002 > /dev/null 2>&1 & P=$!; sleep 1; timeout $((S+40)) python3 monkey.py $((8200+s)) $s $S ${PAGES:+"$PAGES"}; kill $P) & J="$J $!"; n=$((n+1)); [ $((n % 2)) = 0 ] && { wait $J; J=; }; done; [ -n "$J" ] && wait $J; kill $A
