#!/usr/bin/env bash
# broadcast.sh <info|warning|critical> <page>...: the pages dumped in both clients with the site's broadcast up (kept as b-<page>)
cd ~/qwl-menuqc/review/rig; lv=$1; shift; o=(); for p in "$@"; do o+=("$p=b-${p%%[+@~_]*}"); done
python3 proxy.py 8021 > /dev/null 2>&1 & A=$!; python3 proxy.py 8022 > /dev/null 2>&1 & B=$!; sleep 1
M='{"message":{"id":1798199936,"level":"'$lv'","text":"Copenhagen is down for an hour from 21:00: the disks are being swapped. Matches go to Stockholm and Hamburg till then."}}'
for p in 8021 8022; do curl -s -o /dev/null -d '{"/api/system-message":'"$M"',"GET /api/system-message":'"$M"'}' http://127.0.0.1:$p/_give; done
API=http://127.0.0.1:8021 timeout ${T:-58} python3 dumps.py -o "${o[@]}" & API=http://127.0.0.1:8022 timeout ${T:-58} python3 dumps.py -v "${o[@]}" & wait %3 %4; kill $A $B
