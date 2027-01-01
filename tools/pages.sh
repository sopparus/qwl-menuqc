#!/usr/bin/env bash
# pages.sh <out.png> <page[:about[:view[:overlay]]]>... : the QC menu's pages, live from the local API, a sheet of them (3 at a time)
cd ~/qwl-menuqc; out=$1; shift; f=()
for a in "$@"; do IFS=: read -r p ab v ov <<<"$a"; n=pg-$p$(echo "$ab" | tr -cd a-zA-Z0-9-)-${v:-0}${ov}; tools/shot.sh menu $n "+pr_enable_uriget 1 +qwl_api http://127.0.0.1:8001 ${PRE:-} +qwl_go $p ${ab:-.} ${v:-0} $ov" ${AT:-7} &
 f+=(run/shots/menu-$n-${AT:-7}.png); while [ $(jobs -rp | wc -l) -ge 3 ]; do sleep 0.3; done; done; wait
montage "${f[@]}" -tile ${COLS:-2}x -depth 8 -geometry 1000x+4+4 $out
