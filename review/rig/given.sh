#!/usr/bin/env bash
# given.sh <address> <file.json> <page>...: the pages dumped in both clients with that answer to that address (kept as g-<page>)
cd ~/qwl-menuqc/review/rig; ad=$1; js=$2; shift 2; o=(); for p in "$@"; do n=${p//[@~,]/-}; o+=("$p=g-$n"); done
python3 proxy.py 8021 > /dev/null 2>&1 & A=$!; python3 proxy.py 8022 > /dev/null 2>&1 & B=$!; sleep 1
for p in 8021 8022; do python3 -c "import json,sys; d=json.load(open('$js')); print(json.dumps({'$ad':d,'GET $ad':d}))" | curl -s -o /dev/null -d @- http://127.0.0.1:$p/_give; done
API=http://127.0.0.1:8021 timeout ${T:-58} python3 dumps.py -o "${o[@]}" & API=http://127.0.0.1:8022 timeout ${T:-58} python3 dumps.py -v "${o[@]}" & wait %3 %4; kill $A $B
