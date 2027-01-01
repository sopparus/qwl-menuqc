#!/usr/bin/env bash
# mock.sh <out name> <mock state[.side][@seconds]>... : the made-up states photographed, three at a time, on a sheet (COLS, SHEET)
cd ~/qwl-menuqc; out=$HOME/qwl-menuqc/run/tmp/$1.png; shift; f=()
for a in "$@"; do at=${a#*@}; [ "$at" = "$a" ] && at=7; m=${a%@*}; s=${m#*.}; [ "$s" = "$m" ] && s=1; m=${m%.*}; n=mk-$m$s-$at
 tools/shot.sh menu $n "+pr_enable_uriget 1 +qwl_api http://127.0.0.1:8001 +qwl_noorb 1 +qwl_mock $m $s" $at & f+=(run/shots/menu-$n-$at.png); while [ $(jobs -rp | wc -l) -ge 3 ]; do sleep 0.2; done; done; wait
montage "${f[@]}" -tile ${COLS:-2}x -depth 8 -geometry 1000x+4+4 $out; grep -hi 'error\|fault' run/shots/menu-mk-*.log | sort | uniq -c | head -5
