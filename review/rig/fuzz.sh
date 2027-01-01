#!/usr/bin/env bash
# fuzz.sh <seed> <mode>...: the page walk with the answers spoiled, three clients at a time, a mode after another -> review/rig-fuzz-<mode>-<seed>.txt
cd ~/qwl-menuqc/review; seed=$1; shift; pids=()
for i in 1 2 3; do python3 rig/proxy.py 810$i & pids+=($!); done; trap 'kill ${pids[@]}' EXIT; sleep 1
for m in "$@"; do
 for i in 1 2 3; do curl -s "127.0.0.1:810$i/_ctl?mode=$m&seed=$seed&rate=${RATE:-0.3}&only=${ONLY:-GET}" > /dev/null; python3 rig/walk.py fz$i http://127.0.0.1:810$i all $i/3 ${SECS:-1.2} > rig-fuzz-$m-$seed-$i.txt 2>&1 & w[$i]=$!; done
 wait ${w[1]} ${w[2]} ${w[3]}; cat rig-fuzz-$m-$seed-[123].txt > rig-fuzz-$m-$seed.txt; rm rig-fuzz-$m-$seed-[123].txt; echo "$m: $(grep -c '^FAIL' rig-fuzz-$m-$seed.txt) errors, $(grep -c 'DIED' rig-fuzz-$m-$seed.txt) died"
done
