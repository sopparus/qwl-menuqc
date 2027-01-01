#!/usr/bin/env bash
# with8002.sh <proxy port> <script> <args>...: a script against the monkey's API
source ~/qwl-menuqc/run/env.sh; export QWLEAGUE_DB_PATH=$QWL/run/data-monkey/menu.db QWLEAGUE_PUBLIC_URL=http://127.0.0.1:8002 QWLEAGUE_API=http://127.0.0.1:8002
(cd ~/qwl-menuqc/brain/backend/api && exec $PY -m uvicorn main:app --host 127.0.0.1 --port 8002 >> ~/qwl-menuqc/run/api-monkey.log 2>&1) & A=$!; cd ~/qwl-menuqc/review/rig; for i in $(seq 40); do curl -s -m 1 -o /dev/null http://127.0.0.1:8002/api/regions && break; sleep .5; done
p=$1; shift; python3 proxy.py $p http://127.0.0.1:8002 > /dev/null 2>&1 & P=$!; sleep 1; s=$1; shift; timeout ${T:-100} ${PYX:-python3} $s $p "$@"; kill $P $A
