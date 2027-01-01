#!/usr/bin/env bash
# prodwalk.sh <port>: three clients through one proxy with the real site's public pages
cd ~/qwl-menuqc/review/rig; python3 proxy.py $1 > /dev/null 2>&1 & P=$!; sleep 1; curl -s "127.0.0.1:$1/_ctl?prod=1" > /dev/null; curl -s -XPOST -d null "127.0.0.1:$1/_session" > /dev/null
for i in 0 1 2; do timeout ${T:-110} python3 prodscroll.py $1 $i/3 & w[$i]=$!; done; wait ${w[@]}; curl -s 127.0.0.1:$1/_log | grep '^prod' | sort | uniq -c; kill $P
